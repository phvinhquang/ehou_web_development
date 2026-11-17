using System;
using System.Web;
using System.Web.Security;

namespace WebApp.Helpers
{
    /// <summary>
    /// Kiem tra dang nhap va phan quyen O PHIA SERVER.
    /// Chi an menu la KHONG du - nguoi dung go thang URL van vao duoc.
    /// Goi o dau Page_Load cua moi trang can bao ve.
    ///
    /// Vai tro trong website cong ty:
    ///   Admin      - quan tri toan bo: linh vuc, trang gioi thieu, san pham,
    ///                tin tuc, tai khoan, bao cao ban hang
    ///   NhanVien   - XU LY DON HANG va tra loi lien he; khong sua duoc danh
    ///                muc san pham hay tai khoan
    ///   KhachHang  - xem san pham, dat hang, tra cuu don cua chinh minh
    /// </summary>
    public static class AuthGuard
    {
        public const string RoleAdmin = "Admin";
        public const string RoleNhanVien = "NhanVien";
        public const string RoleKhachHang = "KhachHang";

        public static bool IsLoggedIn
        {
            get { return HttpContext.Current.Session["UserID"] != null; }
        }

        public static int CurrentUserId
        {
            get { return IsLoggedIn ? (int)HttpContext.Current.Session["UserID"] : 0; }
        }

        public static string CurrentUserName
        {
            get { return HttpContext.Current.Session["Username"] as string ?? string.Empty; }
        }

        public static string CurrentFullName
        {
            get { return HttpContext.Current.Session["FullName"] as string ?? string.Empty; }
        }

        public static string CurrentRole
        {
            get { return HttpContext.Current.Session["Role"] as string ?? string.Empty; }
        }

        /// <summary>Admin va NhanVien deu duoc vao khu quan tri.</summary>
        public static bool IsQuanLy
        {
            get { return CurrentRole == RoleAdmin || CurrentRole == RoleNhanVien; }
        }

        public static bool IsAdmin
        {
            get { return CurrentRole == RoleAdmin; }
        }

        public static bool IsNhanVien
        {
            get { return CurrentRole == RoleNhanVien; }
        }

        public static bool IsKhachHang
        {
            get { return CurrentRole == RoleKhachHang; }
        }

        public static void SignIn(int userId, string username, string fullName, string role)
        {
            SignIn(userId, username, fullName, role, false);
        }

        /// <summary>
        /// Ghi phien dang nhap.
        /// <paramref name="ghiNho"/> = true thi phat them ve xac thuc Forms co
        /// thoi han dai, de lan sau mo trinh duyet van con dang nhap.
        ///
        /// Ve CHI chua username. Vai tro doc lai tu CSDL moi lan khoi phuc,
        /// nen khong the nang quyen bang cach sua cookie, va admin khoa tai
        /// khoan la co hieu luc ngay.
        /// </summary>
        public static void SignIn(int userId, string username, string fullName,
                                  string role, bool ghiNho)
        {
            HttpContext ctx = HttpContext.Current;
            ctx.Session["UserID"] = userId;
            ctx.Session["Username"] = username;
            ctx.Session["FullName"] = fullName;
            ctx.Session["Role"] = role;

            if (ghiNho)
            {
                FormsAuthentication.SetAuthCookie(username, true);
            }
        }

        /// <summary>Ten tai khoan ghi trong ve xac thuc, rong neu khong co ve.</summary>
        public static string TenTrongVe
        {
            get
            {
                HttpContext ctx = HttpContext.Current;
                if (ctx == null || ctx.User == null || ctx.User.Identity == null) return string.Empty;
                return ctx.User.Identity.IsAuthenticated ? ctx.User.Identity.Name : string.Empty;
            }
        }

        public static void SignOut()
        {
            FormsAuthentication.SignOut();
            HttpContext.Current.Session.Clear();
            HttpContext.Current.Session.Abandon();
        }

        /// <summary>
        /// Bat buoc da dang nhap.
        /// </summary>
        /// <returns>
        /// true khi duoc phep di tiep. false khi da chuyen huong - luc do
        /// trang PHAI return ngay.
        /// </returns>
        public static bool RequireLogin()
        {
            if (IsLoggedIn) return true;

            Redirect("~/Login.aspx");
            return false;
        }

        /// <summary>
        /// Bat buoc thuoc mot trong cac vai tro truyen vao.
        /// </summary>
        /// <returns>
        /// true khi duoc phep di tiep. false khi da chuyen huong - luc do
        /// trang PHAI return ngay.
        /// </returns>
        public static bool RequireRole(params string[] roles)
        {
            if (!RequireLogin()) return false;

            string current = CurrentRole;
            foreach (string r in roles)
            {
                if (string.Equals(current, r,
                                  StringComparison.OrdinalIgnoreCase))
                    return true;
            }

            Redirect("~/Error.aspx?code=403");
            return false;
        }

        /// <summary>
        /// Chuyen huong VA CHAN THAN PHAN HOI.
        ///
        /// SuppressContent = true la dong quan trong nhat trong lop nay.
        ///
        /// Response.Redirect(url, false) chi dat ma 302 va tieu de Location;
        /// no KHONG dung trang lai. CompleteRequest() cung khong: no bo cac
        /// su kien con lai cua duong ong ASP.NET, nhung trang dang chay van
        /// chay het Page_Load roi ket xuat binh thuong.
        ///
        /// Hau qua neu thieu dong nay: mot yeu cau CHUA DANG NHAP toi mot
        /// trang quan tri nhan ve ma 302 - nhung THAN PHAN HOI chua ca noi
        /// dung trang do. Trinh duyet di theo Location nen nguoi dung khong
        /// thay gi, va loi trong y nhu da duoc chan. Nhung curl, may chu
        /// proxy, bo nho dem hay bat ky cong cu nao doc thang than phan hoi
        /// deu doc duoc du lieu do.
        ///
        /// Khong dung Response.Redirect(url, true): cach do nem
        /// ThreadAbortException o giua Page_Load, va moi khoi try/catch tren
        /// duong di phai biet ma tha no ra.
        /// </summary>
        public static void ChuyenHuong(string url)
        {
            HttpContext ctx = HttpContext.Current;

            ctx.Response.Clear();
            ctx.Response.Redirect(url, false);
            ctx.Response.SuppressContent = true;
            ctx.ApplicationInstance.CompleteRequest();
        }

        private static void Redirect(string url)
        {
            ChuyenHuong(url);
        }
    }
}
