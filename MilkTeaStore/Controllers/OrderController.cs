using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using System.Web.Mvc;
using MilkTeaStore.Models;

namespace MilkTeaStore.Controllers
{
    [Authorize]
    public class OrderController : Controller
    {
        private const string CartSessionKey = "Cart";
        private readonly MilkTeaStoreDbContext db = new MilkTeaStoreDbContext();

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Checkout()
        {
            var currentUser = db.Users.FirstOrDefault(u => u.Username == User.Identity.Name && u.IsActive);
            if (currentUser == null)
            {
                return RedirectToAction("Login", "Account");
            }

            var cart = Session[CartSessionKey] as List<CartItem>;
            if (cart == null || !cart.Any())
            {
                TempData["ErrorMessage"] = "Giỏ hàng đang trống. Vui lòng chọn sản phẩm trước khi thanh toán.";
                return RedirectToAction("Index", "Cart");
            }

            var productIds = cart.Select(c => c.ProductId).Distinct().ToList();
            var dbProducts = db.Products
                .Where(p => productIds.Contains(p.ProductId) && p.IsActive)
                .ToDictionary(p => p.ProductId);

            var orderDetails = new List<OrderDetail>();
            decimal totalAmount = 0m;

            foreach (var item in cart)
            {
                Product product;
                if (!dbProducts.TryGetValue(item.ProductId, out product))
                {
                    TempData["ErrorMessage"] = string.Format("Sản phẩm \"{0}\" không còn khả dụng. Vui lòng kiểm tra lại giỏ hàng.", item.ProductName);
                    return RedirectToAction("Index", "Cart");
                }

                var safeQty = Math.Max(1, Math.Min(item.Quantity, 99));
                var lineTotal = product.Price * safeQty;
                totalAmount += lineTotal;

                orderDetails.Add(new OrderDetail
                {
                    ProductId = product.ProductId,
                    ProductName = product.Name,
                    UnitPrice = product.Price,
                    Quantity = safeQty,
                    LineTotal = lineTotal
                });
            }

            if (!orderDetails.Any())
            {
                TempData["ErrorMessage"] = "Không có sản phẩm hợp lệ để thanh toán.";
                return RedirectToAction("Index", "Cart");
            }

            Order order;
            using (var tx = db.Database.BeginTransaction())
            {
                order = new Order
                {
                    UserId = currentUser.UserId,
                    OrderDate = DateTime.Now,
                    TotalAmount = totalAmount,
                    Status = "Paid",
                    OrderDetails = orderDetails
                };

                db.Orders.Add(order);
                db.SaveChanges();
                tx.Commit();
            }

            Session[CartSessionKey] = new List<CartItem>();
            TempData["SuccessMessage"] = "Thanh toán thành công! Cảm ơn bạn đã đặt hàng tại MilkTeaStore.";

            return RedirectToAction("Invoice", new { id = order.OrderId });
        }

        [HttpGet]
        public ActionResult Invoice(int? id)
        {
            if (!id.HasValue)
            {
                return RedirectToAction("Index", "Products");
            }

            var currentUser = db.Users.FirstOrDefault(u => u.Username == User.Identity.Name && u.IsActive);
            if (currentUser == null)
            {
                return RedirectToAction("Login", "Account");
            }

            var order = db.Orders
                .Include(o => o.OrderDetails)
                .Include(o => o.User)
                .FirstOrDefault(o => o.OrderId == id.Value);

            if (order == null)
            {
                return HttpNotFound("Không tìm thấy hóa đơn.");
            }

            bool isOwner = order.UserId == currentUser.UserId;
            bool isAdmin = string.Equals(currentUser.Role, "Admin", StringComparison.OrdinalIgnoreCase);
            if (!isOwner && !isAdmin)
            {
                return new HttpStatusCodeResult(403, "Bạn không có quyền xem hóa đơn này.");
            }

            return View(order);
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                db.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}

