using System;
using System.Linq;
using System.Web.Mvc;
using System.Web.Security;
using MilkTeaStore.Models;
using MilkTeaStore.ViewModels;

namespace MilkTeaStore.Controllers
{
    public class AccountController : Controller
    {
        private readonly MilkTeaStoreDbContext db = new MilkTeaStoreDbContext();

        [AllowAnonymous]
        [HttpGet]
        public ActionResult Login(string returnUrl)
        {
            if (User.Identity.IsAuthenticated)
            {
                return RedirectToAction("Index", "Products");
            }

            var model = new LoginViewModel
            {
                ReturnUrl = returnUrl
            };
            return View(model);
        }

        [AllowAnonymous]
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Login(LoginViewModel model)
        {
            if (!ModelState.IsValid)
            {
                return View(model);
            }

            var username = (model.Username ?? string.Empty).Trim();
            var user = db.Users.FirstOrDefault(u => u.Username == username && u.IsActive);

            if (user == null || !PasswordHasher.VerifyPassword(model.Password, user.PasswordHash))
            {
                ModelState.AddModelError("", "Tên đăng nhập hoặc mật khẩu không đúng.");
                return View(model);
            }

            FormsAuthentication.SetAuthCookie(user.Username, model.RememberMe);
            Session["UserId"] = user.UserId;
            Session["FullName"] = user.FullName;
            Session["UserRole"] = user.Role;

            if (!string.IsNullOrEmpty(model.ReturnUrl) && Url.IsLocalUrl(model.ReturnUrl))
            {
                return Redirect(model.ReturnUrl);
            }

            return RedirectToAction("Index", "Products");
        }

        [Authorize]
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Logout()
        {
            FormsAuthentication.SignOut();
            Session.Clear();
            Session.Abandon();
            return RedirectToAction("Login", "Account");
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

