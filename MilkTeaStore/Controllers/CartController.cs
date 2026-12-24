using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Mvc;
using MilkTeaStore.Models;
using MilkTeaStore.ViewModels;

namespace MilkTeaStore.Controllers
{
    [Authorize]
    public class CartController : Controller
    {
        private const string CartSessionKey = "Cart";
        private readonly MilkTeaStoreDbContext db = new MilkTeaStoreDbContext();

        [HttpGet]
        public ActionResult Index()
        {
            var cart = GetCartFromSession();

            if (cart.Any())
            {
                var productIds = cart.Select(c => c.ProductId).Distinct().ToList();
                var dbProducts = db.Products
                    .Where(p => productIds.Contains(p.ProductId) && p.IsActive)
                    .ToDictionary(p => p.ProductId);

                var syncedCart = new List<CartItem>();
                foreach (var item in cart)
                {
                    Product product;
                    if (dbProducts.TryGetValue(item.ProductId, out product))
                    {
                        syncedCart.Add(new CartItem
                        {
                            ProductId = product.ProductId,
                            ProductName = product.Name,
                            UnitPrice = product.Price,
                            Quantity = item.Quantity
                        });
                    }
                }

                cart = syncedCart;
                Session[CartSessionKey] = cart;
            }

            var viewModel = new CartViewModel
            {
                Items = cart
            };
            return View(viewModel);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Add(int productId, int quantity = 1, string returnUrl = null)
        {
            var product = db.Products.FirstOrDefault(p => p.ProductId == productId && p.IsActive);
            if (product == null)
            {
                TempData["ErrorMessage"] = "Sản phẩm không tồn tại hoặc đã ngừng bán.";
                return RedirectToAction("Index", "Products");
            }

            quantity = Math.Max(1, Math.Min(quantity, 99));

            var cart = GetCartFromSession();
            var existing = cart.FirstOrDefault(i => i.ProductId == product.ProductId);
            if (existing != null)
            {
                existing.ProductName = product.Name;
                existing.UnitPrice = product.Price;
                existing.Quantity = Math.Min(existing.Quantity + quantity, 99);
            }
            else
            {
                cart.Add(new CartItem
                {
                    ProductId = product.ProductId,
                    ProductName = product.Name,
                    UnitPrice = product.Price,
                    Quantity = quantity
                });
            }

            Session[CartSessionKey] = cart;
            TempData["SuccessMessage"] = string.Format("Đã thêm \"{0}\" vào giỏ hàng.", product.Name);

            if (!string.IsNullOrEmpty(returnUrl) && Url.IsLocalUrl(returnUrl))
            {
                return Redirect(returnUrl);
            }

            return RedirectToAction("Details", "Products", new { id = product.ProductId });
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Remove(int productId)
        {
            var cart = GetCartFromSession();
            var item = cart.FirstOrDefault(i => i.ProductId == productId);
            if (item != null)
            {
                cart.Remove(item);
                Session[CartSessionKey] = cart;
                TempData["SuccessMessage"] = string.Format("Đã xóa \"{0}\" khỏi giỏ hàng.", item.ProductName);
            }

            return RedirectToAction("Index");
        }

        private List<CartItem> GetCartFromSession()
        {
            var cart = Session[CartSessionKey] as List<CartItem>;
            if (cart == null)
            {
                cart = new List<CartItem>();
                Session[CartSessionKey] = cart;
            }
            return cart;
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

