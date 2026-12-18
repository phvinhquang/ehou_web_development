using System;
using System.Web.UI;
using WebApp.Helpers;

namespace WebApp.MasterPages
{
    /// <summary>
    /// Layout khu quan tri.
    ///
    /// Master page chan lop thu nhat: nguoi chua dang nhap hoac khong phai
    /// Admin/NhanVien bi day ra ngay. Nhung day CHI la lop thu nhat - tung
    /// trang van tu kiem quyen cua rieng no, vi mot so trang chi Admin duoc
    /// vao chu NhanVien thi khong.
    /// </summary>
    public partial class Admin : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.IsLoggedIn)
            {
                Response.Redirect("~/Login.aspx?ReturnUrl="
                    + Server.UrlEncode(Request.RawUrl), false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!AuthGuard.IsQuanLy)
            {
                Response.Redirect("~/Error.aspx?code=403", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            HienNguoiDung();
            AnMucKhongDuQuyen();
        }

        private void HienNguoiDung()
        {
            string ten = string.IsNullOrEmpty(AuthGuard.CurrentFullName)
                         ? AuthGuard.CurrentUserName
                         : AuthGuard.CurrentFullName;

            string vai = AuthGuard.IsAdmin ? "Quản trị" : "Nhân viên";

            ltNguoiDung.Text = Server.HtmlEncode(ten)
                               + " (" + Server.HtmlEncode(vai) + ")";

            ltChuCaiDau.Text = string.IsNullOrWhiteSpace(ten)
                               ? "?"
                               : Server.HtmlEncode(ten.Trim().Substring(0, 1).ToUpper());
        }

        /// <summary>
        /// NhanVien chi xu ly don hang va tra loi lien he. Danh muc san pham,
        /// noi dung gioi thieu, tin tuc, bao cao va tai khoan la viec cua
        /// Admin.
        /// </summary>
        private void AnMucKhongDuQuyen()
        {
            bool admin = AuthGuard.IsAdmin;

            mnSanPham.Visible = admin;
            mnLoaiSanPham.Visible = admin;
            mnLinhVuc.Visible = admin;
            mnTrangTinh.Visible = admin;
            mnTin.Visible = admin;
            mnBaoCao.Visible = admin;
            mnNguoiDung.Visible = admin;
            mnThongKeLoai.Visible = admin;
        }
    }
}
