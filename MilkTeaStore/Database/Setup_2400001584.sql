-- ============================================================================
-- MilkTeaStore - SQL Server Setup Script
-- Database Name : 2400001584 (MSSV)
-- SQL Instance  : localhost\MSSQLSERVER01 (SQL Server 2025 Developer)
-- Authentication: Windows Authentication
-- Notes:
--   - Script is idempotent (safe to re-run, never drops existing data).
--   - Run with UTF-8 encoding (e.g., sqlcmd -S "localhost\MSSQLSERVER01" -E -f 65001 -i Setup_2400001584.sql)
--   - Demo passwords are stored as PBKDF2-HMAC-SHA256 hashes (iterations.saltBase64.hashBase64).
-- ============================================================================

IF DB_ID(N'2400001584') IS NULL
BEGIN
    CREATE DATABASE [2400001584];
END
GO

USE [2400001584];
GO

-- 1. Users table
IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Users
    (
        UserId       INT IDENTITY(1,1) NOT NULL,
        Username     NVARCHAR(50)      NOT NULL,
        PasswordHash NVARCHAR(256)     NOT NULL,
        FullName     NVARCHAR(100)     NOT NULL,
        Role         NVARCHAR(20)      NOT NULL CONSTRAINT DF_Users_Role DEFAULT (N'Customer'),
        IsActive     BIT               NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT (1),
        CreatedAt    DATETIME          NOT NULL CONSTRAINT DF_Users_CreatedAt DEFAULT (GETDATE()),
        CONSTRAINT PK_Users PRIMARY KEY CLUSTERED (UserId),
        CONSTRAINT UQ_Users_Username UNIQUE (Username)
    );
END
GO

-- 2. Products table
IF OBJECT_ID(N'dbo.Products', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Products
    (
        ProductId   INT IDENTITY(1,1) NOT NULL,
        Name        NVARCHAR(150)     NOT NULL,
        Description NVARCHAR(1000)    NOT NULL,
        Price       DECIMAL(18,2)     NOT NULL,
        ImageUrl    NVARCHAR(255)     NULL,
        IsActive    BIT               NOT NULL CONSTRAINT DF_Products_IsActive DEFAULT (1),
        CONSTRAINT PK_Products PRIMARY KEY CLUSTERED (ProductId),
        CONSTRAINT CK_Products_Price CHECK (Price >= 0)
    );
END
GO

IF COL_LENGTH(N'dbo.Products', N'ImageUrl') IS NULL
BEGIN
    ALTER TABLE dbo.Products ADD ImageUrl NVARCHAR(255) NULL;
END
GO

-- 3. Orders table
IF OBJECT_ID(N'dbo.Orders', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Orders
    (
        OrderId     INT IDENTITY(1,1) NOT NULL,
        UserId      INT               NOT NULL,
        OrderDate   DATETIME          NOT NULL CONSTRAINT DF_Orders_OrderDate DEFAULT (GETDATE()),
        TotalAmount DECIMAL(18,2)     NOT NULL,
        Status      NVARCHAR(30)      NOT NULL CONSTRAINT DF_Orders_Status DEFAULT (N'Paid'),
        CONSTRAINT PK_Orders PRIMARY KEY CLUSTERED (OrderId),
        CONSTRAINT FK_Orders_Users FOREIGN KEY (UserId) REFERENCES dbo.Users (UserId),
        CONSTRAINT CK_Orders_TotalAmount CHECK (TotalAmount >= 0)
    );
END
GO

-- 4. OrderDetails table (stores ProductName and UnitPrice snapshot at purchase time)
IF OBJECT_ID(N'dbo.OrderDetails', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.OrderDetails
    (
        OrderDetailId INT IDENTITY(1,1) NOT NULL,
        OrderId       INT               NOT NULL,
        ProductId     INT               NOT NULL,
        ProductName   NVARCHAR(150)     NOT NULL,
        UnitPrice     DECIMAL(18,2)     NOT NULL,
        Quantity      INT               NOT NULL,
        LineTotal     DECIMAL(18,2)     NOT NULL,
        CONSTRAINT PK_OrderDetails PRIMARY KEY CLUSTERED (OrderDetailId),
        CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderId) REFERENCES dbo.Orders (OrderId),
        CONSTRAINT FK_OrderDetails_Products FOREIGN KEY (ProductId) REFERENCES dbo.Products (ProductId),
        CONSTRAINT CK_OrderDetails_UnitPrice CHECK (UnitPrice >= 0),
        CONSTRAINT CK_OrderDetails_Quantity CHECK (Quantity > 0),
        CONSTRAINT CK_OrderDetails_LineTotal CHECK (LineTotal >= 0)
    );
END
GO

-- ============================================================================
-- Seed Demo Users (PBKDF2-HMAC-SHA256, 100000 iterations)
-- Demo plaintext credentials (for local testing only):
--   student   / 123456   (Customer)
--   customer2 / 123456   (Customer - for ownership/403 testing)
--   admin     / admin123 (Admin)
-- ============================================================================

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = N'student')
BEGIN
    INSERT INTO dbo.Users (Username, PasswordHash, FullName, Role, IsActive)
    VALUES (
        N'student',
        N'100000.xJ6J9L/iuVHjoy55/2N/vA==.4mcvbuba6LWSohiml7N2vcuSWrPevaTOGALX7nhGE1g=',
        N'Phùng Thị Ngọc Linh',
        N'Customer',
        1
    );
END

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = N'customer2')
BEGIN
    INSERT INTO dbo.Users (Username, PasswordHash, FullName, Role, IsActive)
    VALUES (
        N'customer2',
        N'100000.hOavbaqZozj7A1/uWdwogg==.pMX5I1WjUhHuYLohAyFYA8KKvW9O26vejCyX2cav/2w=',
        N'Trần Minh Quân',
        N'Customer',
        1
    );
END

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = N'admin')
BEGIN
    INSERT INTO dbo.Users (Username, PasswordHash, FullName, Role, IsActive)
    VALUES (
        N'admin',
        N'100000.D1MgYek9vT/bidOrBD8liA==.k2h9d0jiAcHZTIiSKpAQ8msJizuv/yqA5pTHl9OnYDs=',
        N'Quản trị MilkTeaStore',
        N'Admin',
        1
    );
END
GO

-- ============================================================================
-- Seed Milk Tea Products (8 items)
-- ============================================================================

IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Name = N'Trà Sữa Trân Châu Đường Đen')
BEGIN
    INSERT INTO dbo.Products (Name, Description, Price, ImageUrl, IsActive)
    VALUES (
        N'Trà Sữa Trân Châu Đường Đen',
        N'Sữa tươi béo nhẹ hòa quyện cùng trân châu đen nấu chậm với đường đen nguyên chất, dẻo thơm ngọt dịu.',
        35000.00,
        N'~/Content/Images/Products/tra-sua-tran-chau-duong-den.jpg',
        1
    );
END
ELSE
BEGIN
    UPDATE dbo.Products
    SET ImageUrl = N'~/Content/Images/Products/tra-sua-tran-chau-duong-den.jpg'
    WHERE Name = N'Trà Sữa Trân Châu Đường Đen' AND (ImageUrl IS NULL OR ImageUrl = N'');
END

IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Name = N'Trà Sữa Truyền Thống')
BEGIN
    INSERT INTO dbo.Products (Name, Description, Price, ImageUrl, IsActive)
    VALUES (
        N'Trà Sữa Truyền Thống',
        N'Hồng trà đậm vị pha cùng sữa thơm béo theo công thức truyền thống, dễ uống và hợp khẩu vị mọi lứa tuổi.',
        28000.00,
        N'~/Content/Images/Products/tra-sua-truyen-thong.jpg',
        1
    );
END
ELSE
BEGIN
    UPDATE dbo.Products
    SET ImageUrl = N'~/Content/Images/Products/tra-sua-truyen-thong.jpg'
    WHERE Name = N'Trà Sữa Truyền Thống' AND (ImageUrl IS NULL OR ImageUrl = N'');
END

IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Name = N'Trà Sữa Matcha Đậu Đỏ')
BEGIN
    INSERT INTO dbo.Products (Name, Description, Price, ImageUrl, IsActive)
    VALUES (
        N'Trà Sữa Matcha Đậu Đỏ',
        N'Bột trà xanh matcha thơm mát kết hợp sữa béo mịn và topping đậu đỏ hầm mềm bùi ngọt.',
        40000.00,
        N'~/Content/Images/Products/tra-sua-dau-do.jpg',
        1
    );
END
ELSE
BEGIN
    UPDATE dbo.Products
    SET ImageUrl = N'~/Content/Images/Products/tra-sua-dau-do.jpg'
    WHERE Name = N'Trà Sữa Matcha Đậu Đỏ' AND (ImageUrl IS NULL OR ImageUrl = N'');
END

IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Name = N'Trà Sữa Ô Long Kem Cheese')
BEGIN
    INSERT INTO dbo.Products (Name, Description, Price, ImageUrl, IsActive)
    VALUES (
        N'Trà Sữa Ô Long Kem Cheese',
        N'Trà ô long rang thơm hậu ngọt phủ lớp kem phô mai mặn béo sánh mịn đầy cuốn hút.',
        42000.00,
        N'~/Content/Images/Products/tra-olong-kem-cheese.jpg',
        1
    );
END
ELSE
BEGIN
    UPDATE dbo.Products
    SET ImageUrl = N'~/Content/Images/Products/tra-olong-kem-cheese.jpg'
    WHERE Name = N'Trà Sữa Ô Long Kem Cheese' AND (ImageUrl IS NULL OR ImageUrl = N'');
END

IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Name = N'Trà Sữa Khoai Môn Tươi')
BEGIN
    INSERT INTO dbo.Products (Name, Description, Price, ImageUrl, IsActive)
    VALUES (
        N'Trà Sữa Khoai Môn Tươi',
        N'Khoai môn tươi nghiền mịn hòa quyện cùng trà sữa béo thơm, mang sắc tím dịu nhẹ tự nhiên.',
        38000.00,
        N'~/Content/Images/Products/tra-sua-khoai-mon.jpg',
        1
    );
END
ELSE
BEGIN
    UPDATE dbo.Products
    SET ImageUrl = N'~/Content/Images/Products/tra-sua-khoai-mon.jpg'
    WHERE Name = N'Trà Sữa Khoai Môn Tươi' AND (ImageUrl IS NULL OR ImageUrl = N'');
END

IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Name = N'Trà Sữa Socola Pudding')
BEGIN
    INSERT INTO dbo.Products (Name, Description, Price, ImageUrl, IsActive)
    VALUES (
        N'Trà Sữa Socola Pudding',
        N'Vị cacao socola đậm đà kết hợp sữa ngọt vừa và pudding trứng mềm mịn tan ngay trong miệng.',
        39000.00,
        N'~/Content/Images/Products/tra-sua-pudding-socola.jpg',
        1
    );
END
ELSE
BEGIN
    UPDATE dbo.Products
    SET ImageUrl = N'~/Content/Images/Products/tra-sua-pudding-socola.jpg'
    WHERE Name = N'Trà Sữa Socola Pudding' AND (ImageUrl IS NULL OR ImageUrl = N'');
END

IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Name = N'Trà Đào Cam Sả')
BEGIN
    INSERT INTO dbo.Products (Name, Description, Price, ImageUrl, IsActive)
    VALUES (
        N'Trà Đào Cam Sả',
        N'Hồng trà thanh mát kết hợp miếng đào giòn ngọt, cam vàng tươi và hương sả nhẹ nhàng giải khát.',
        35000.00,
        N'~/Content/Images/Products/tra-dao-cam-sa.jpg',
        1
    );
END
ELSE
BEGIN
    UPDATE dbo.Products
    SET ImageUrl = N'~/Content/Images/Products/tra-dao-cam-sa.jpg'
    WHERE Name = N'Trà Đào Cam Sả' AND (ImageUrl IS NULL OR ImageUrl = N'');
END

IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Name = N'Hồng Trà Sữa Trân Châu Trắng')
BEGIN
    INSERT INTO dbo.Products (Name, Description, Price, ImageUrl, IsActive)
    VALUES (
        N'Hồng Trà Sữa Trân Châu Trắng',
        N'Hồng trà sữa thanh nhẹ ăn kèm trân châu trắng dai giòn sần sật, ít ngấy và rất dễ uống.',
        32000.00,
        N'~/Content/Images/Products/hong-tra-tran-chau-trang.jpg',
        1
    );
END
ELSE
BEGIN
    UPDATE dbo.Products
    SET ImageUrl = N'~/Content/Images/Products/hong-tra-tran-chau-trang.jpg'
    WHERE Name = N'Hồng Trà Sữa Trân Châu Trắng' AND (ImageUrl IS NULL OR ImageUrl = N'');
END
GO

