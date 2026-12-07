using System;
using WebApp.BLL;
using WebApp.Helpers;

namespace WebApp.Pages
{
    /// <summary>
    /// Doi mat khau cua chinh nguoi dang dang nhap.
    ///
    /// BAT BUOC nhap mat khau hien tai (kiem trong UserBLL.DoiMatKhau): neu khong,
    /// ai ngoi vao may con dang mo phien cua nguoi khac cung doi duoc mat khau
    /// va chiem han tai khoan. Ma tai khoan lay tu phien, khong tu bieu mau.
    ///
    /// Buoc nhap mat khau hien tai cung la mot cho de DO MAT KHAU cho ke dang
    /// ngoi truoc may da dang nhap, nen dung chung bo gioi han voi dang nhap
    /// (DangNhapThrottle): sai nhieu lan thi bi khoa tam thoi.
    /// </summary>
    public partial class DoiMatKhau : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireLogin()) return;
        }

        protected void btnDoi_Click(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireLogin()) return;

            Page.Validate("vgDoiMK");
            if (!Page.IsValid) return;

            pnlOk.Visible = false;
            pnlError.Visible = false;

            // Khoa theo ma tai khoan (khong theo ten nguoi go) de khong the do
            // mat khau bang cach chay qua nhieu bieu mau.
            string khoa = "doimk-" + AuthGuard.CurrentUserId;
            string biKhoa;
            if (DangNhapThrottle.BiKhoa(khoa, out biKhoa))
            {
                pnlError.Visible = true;
                ltError.Text = Server.HtmlEncode(biKhoa);
                return;
            }

            string error;
            bool ok = UserBLL.DoiMatKhau(AuthGuard.CurrentUserId,
                                       txtCu.Text, txtMoi.Text, out error);

            if (!ok)
            {
                DangNhapThrottle.GhiThatBai(khoa);
                pnlError.Visible = true;
                ltError.Text = Server.HtmlEncode(error);
                return;
            }

            DangNhapThrottle.GhiThanhCong(khoa);

            // Xoa sach o nhap sau khi doi thanh cong, de mat khau khong nam lai
            // trong ViewState hay hien lai khi bam Lui.
            txtCu.Text = string.Empty;
            txtMoi.Text = string.Empty;
            txtNhacLai.Text = string.Empty;

            pnlOk.Visible = true;
            ltOk.Text = "Đã đổi mật khẩu. Lần đăng nhập sau hãy dùng mật khẩu mới.";
        }
    }
}
