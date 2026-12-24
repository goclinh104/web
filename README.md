# MilkTeaStore
Website bán trà sữa phục vụ đồ án môn **Lập trình Web** (Khoa CNTT – Trường Đại học Nguyễn Tất Thành).

## Công nghệ sử dụng

- **Framework:** ASP.NET MVC 5 (`5.2.9`) trên `.NET Framework 4.8.1`
- **ORM / Data Access:** Entity Framework 6 (`6.5.1`) & ADO.NET (`System.Data.SqlClient`)
- **Truy vấn:** LINQ to Entities
- **Cơ sở dữ liệu:** SQL Server (`localhost\MSSQLSERVER01`), tên database: **`2400001584`**
- **Giao diện:** Razor Views, Bootstrap `5.2.3`, CSS (`MilkTeaStore/Content/Site.css`)
- **Thiết kế UI:** [MilkTeaStore UI Design (Figma)](https://www.figma.com/design/K8DipvaOSAMChg5HZpj3qi)

## Các chức năng chính

1. **Đăng nhập** (`/Account/Login`) — Forms Authentication, mật khẩu băm PBKDF2-HMAC-SHA256.
2. **Danh sách sản phẩm** (`/Products/Index`) — tên sản phẩm, giá tiền, nút `Xem giỏ hàng`.
3. **Chi tiết sản phẩm** (`/Products/Details/{id}`) — tên, giá, mô tả chi tiết, chọn số lượng, `Thêm vào giỏ hàng` và `Xem giỏ hàng`.
4. **Giỏ hàng** (`/Cart/Index`) — lưu bằng ASP.NET Session, hiển thị danh sách sản phẩm, giá từng sản phẩm, số lượng, thành tiền, nút `Xóa`, tổng tiền và nút `Thanh toán`.
5. **Hóa đơn** (`/Order/Invoice/{id}`) — sau khi thanh toán, lưu đơn hàng vào SQL Server kèm snapshot `ProductName`/`UnitPrice`, hiển thị danh sách sản phẩm đã mua, giá từng sản phẩm, tổng thanh toán và kiểm tra quyền sở hữu (`403`).

## Hướng dẫn cài đặt và chạy local

### 1. Thiết lập SQL Server

Chạy file [Setup_2400001584.sql](MilkTeaStore/Database/Setup_2400001584.sql) bằng **SSMS** hoặc **sqlcmd** (UTF-8):

```powershell
sqlcmd -S "localhost\MSSQLSERVER01" -E -f 65001 -i "MilkTeaStore\Database\Setup_2400001584.sql"
```


### 2. Mở và chạy bằng Visual Studio

1. Mở `MilkTeaStore/MilkTeaStore.sln` trong **Microsoft Visual Studio**.
2. Kiểm tra NuGet packages (đã kèm sẵn trong `MilkTeaStore/packages/`).
3. Nhấn **F5** hoặc **Ctrl+F5** để chạy ứng dụng bằng IIS Express (`https://localhost:44319/`).

### 3. Tài khoản đăng nhập mẫu (chỉ dùng local/demo)

| Username | Password | Vai trò |
|---|---|---|
| `student` | `123456` | Khách hàng |
| `customer2` | `123456` | Khách hàng 2 (dùng kiểm tra bảo vệ hóa đơn `403`) |
| `admin` | `admin123` | Quản trị |

## Cấu trúc thư mục chính

```text
web/
├── MilkTeaStore/                 # Project ASP.NET MVC 5 (.NET Framework 4.8.1)
│   ├── Controllers/              # Account, Products, Cart, Order, Home
│   ├── Models/                   # User, Product, Order, OrderDetail, CartItem, DbContext, PasswordHasher
│   ├── ViewModels/               # LoginViewModel, CartViewModel
│   ├── Views/                    # Razor Views cho 5 màn hình & _Layout
│   ├── Database/Setup_2400001584.sql
│   ├── Content/Site.css
│   └── Web.config
├── docs/
│   ├── requirements/             # Đề bài và mẫu báo cáo PDF
│   ├── design/FIGMA_LINK.md      # Link Figma, sitemap, design tokens
│   └── report/REPORT_OUTLINE.md  # Đề cương báo cáo khớp mẫu PDF
└── README.md
```

## Checklist nộp bài

- [x] ASP.NET MVC 5 trên `.NET Framework 4.8.1` + EF6 (`6.5.1`) + LINQ + SQL Server local (`2400001584`).
- [x] Có file `MilkTeaStore/Database/Setup_2400001584.sql`.
- [x] Đầy đủ 5 chức năng theo đề bài và tài liệu Figma + đề cương báo cáo.
- [x] Push code lên GitHub.
