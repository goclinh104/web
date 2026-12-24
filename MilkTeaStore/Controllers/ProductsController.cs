using System.Collections.Generic;
using System.Linq;
using System.Web.Mvc;
using MilkTeaStore.Models;

namespace MilkTeaStore.Controllers
{
    [Authorize]
    public class ProductsController : Controller
    {
        private readonly MilkTeaStoreDbContext db = new MilkTeaStoreDbContext();

        [HttpGet]
        public ActionResult Index()
        {
            var products = db.Products
                .Where(p => p.IsActive)
                .OrderBy(p => p.ProductId)
                .ToList();

            ViewBag.CartCount = GetCartItemCount();
            return View(products);
        }

        [HttpGet]
        public ActionResult Details(int? id)
        {
            if (!id.HasValue)
            {
                return RedirectToAction("Index");
            }

            var product = db.Products
                .FirstOrDefault(p => p.ProductId == id.Value && p.IsActive);

            if (product == null)
            {
                return HttpNotFound("Không tìm thấy sản phẩm.");
            }

            ViewBag.CartCount = GetCartItemCount();
            return View(product);
        }

        private int GetCartItemCount()
        {
            var cart = Session["Cart"] as List<CartItem>;
            return cart != null ? cart.Sum(i => i.Quantity) : 0;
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

