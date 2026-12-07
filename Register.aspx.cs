using System;
using WebApp.BLL;
using WebApp.Helpers;

namespace WebApp
{
    public partial class Register : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            /* Da dang nhap thi khong con ly do o trang dang ky */
            if (!IsPostBack && AuthGuard.IsLoggedIn)
            {
                Response.Redirect("~/Default.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        protected void btnDangKy_Click(object sender, EventArgs e)
        {
            /* Kiem tra LAI o server. Validator chi chay o client - tat
               JavaScript la qua duoc het. */
            Page.Validate("vgDangKy");
            if (!Page.IsValid) return;

            try
            {
                string error;
                int id = UserBLL.DangKyKhachHang(
                    txtUsername.Text, txtPassword.Text, txtHoTen.Text,
                    txtEmail.Text, txtDienThoai.Text, txtDiaChi.Text,
                    out error);

                if (id <= 0)
                {
                    ShowMessage(error, false);
                    return;
                }

                pnlForm.Visible = false;
                ShowMessage("Đã tạo tài khoản thành công. "
                            + "Bạn có thể đăng nhập ngay bây giờ.", true);
            }
            catch (Exception ex)
            {
                /* KHONG hien ex.Message ra nguoi dung - lo cau truc he thong */
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Hệ thống đang bận. Vui lòng thử lại sau.", false);
            }
        }

        protected void btnBoQua_Click(object sender, EventArgs e)
        {
            txtUsername.Text = string.Empty;
            txtHoTen.Text = string.Empty;
            txtPassword.Text = string.Empty;
            txtPassword2.Text = string.Empty;
            txtEmail.Text = string.Empty;
            txtDienThoai.Text = string.Empty;
            txtDiaChi.Text = string.Empty;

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
