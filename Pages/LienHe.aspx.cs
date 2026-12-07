using System;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Gui lien he. Mang "lien he / phan hoi khach hang" cua de bai.
    ///
    /// O nay KHONG nhan HTML - khach khong co nhu cau dinh dang, nen lop chan
    /// Request Validation mac dinh cua ASP.NET duoc giu nguyen cho trang nay.
    /// Trang chi doi CACH BAO LOI thanh mot cau tieng Viet, xem OnError.
    /// </summary>
    public partial class LienHe : BasePage
    {
        /// <summary>
        /// Bat rieng loi cua Request Validation de doi trang loi vang cua
        /// ASP.NET thanh mot cau tieng Viet ro rang.
        ///
        /// O day chi doi CACH BAO LOI, khong he noi long viec chan: du lieu
        /// nguy hiem van khong bao gio den duoc tang nghiep vu.
        ///
        /// Chuyen huong kem ?loihtml=1 thay vi ket xuat lai tai cho: khi ngoai
        /// le nay xay ra, ASP.NET chua dung xong cay control nen ket xuat lai
        /// se nem tiep mot ngoai le khac.
        /// </summary>
        protected override void OnError(EventArgs e)
        {
            if (Server.GetLastError() is System.Web.HttpRequestValidationException)
            {
                Server.ClearError();
                Response.Redirect("~/Pages/LienHe.aspx?loihtml=1", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            base.OnError(e);
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            if (Request.QueryString["loihtml"] == "1")
            {
                ShowMessage("Nội dung liên hệ không được chứa thẻ HTML. "
                            + "Vui lòng gửi lại bằng văn bản thường.", false);
            }

            DienSanThongTin();
        }

        /// <summary>Khach da dang nhap thi dien san ho ten, email, dien thoai.</summary>
        private void DienSanThongTin()
        {
            if (!AuthGuard.IsLoggedIn) return;

            UserModel u = UserBLL.GetById(AuthGuard.CurrentUserId);
            if (u == null) return;

            txtHoTen.Text = string.IsNullOrEmpty(u.FullName) ? u.Username : u.FullName;
            txtEmail.Text = u.Email;
            txtDienThoai.Text = u.DienThoai;
        }

        protected void btnGui_Click(object sender, EventArgs e)
        {
            Page.Validate("vgLienHe");
            if (!Page.IsValid) return;

            try
            {
                LienHeModel m = new LienHeModel
                {
                    HoTen = txtHoTen.Text,
                    Email = txtEmail.Text,
                    DienThoai = txtDienThoai.Text,
                    ChuDe = txtChuDe.Text,
                    NoiDung = txtNoiDung.Text
                };

                string error;
                int ma = LienHeBLL.Gui(m, out error);

                if (ma <= 0)
                {
                    ShowMessage(error, false);
                    return;
                }

                pnlForm.Visible = false;
                ShowMessage("Đã gửi liên hệ. Chúng tôi sẽ phản hồi trong giờ "
                            + "làm việc. Cảm ơn bạn đã liên hệ với công ty.", true);
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không gửi được liên hệ. Vui lòng thử lại.", false);
            }
        }

        protected void btnBoQua_Click(object sender, EventArgs e)
        {
            txtChuDe.Text = string.Empty;
            txtNoiDung.Text = string.Empty;
            pnlMessage.Visible = false;
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
