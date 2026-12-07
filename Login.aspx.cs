using System;
using System.Web.UI;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp
{
    public partial class Login : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (AuthGuard.IsLoggedIn)
                {
                    Response.Redirect("~/Default.aspx");
                    return;
                }
                txtUsername.Focus();
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            // Kiem tra LAI o server. Validator chi chay o client - tat JavaScript la qua duoc.
            Page.Validate("vgLogin");
            if (!Page.IsValid) return;

            string sUsername = txtUsername.Text.Trim();
            string sPassword = txtPassword.Text;

            try
            {
                string error;
                UserModel user = UserBLL.Login(sUsername, sPassword, out error);

                if (user == null)
                {
                    ShowError(error);
                    return;
                }

                AuthGuard.SignIn(user.UserID, user.Username, user.FullName,
                                 user.Role, chkGhiNho.Checked);

                string returnUrl = Request.QueryString["ReturnUrl"];
                if (!string.IsNullOrEmpty(returnUrl) && returnUrl.StartsWith("/") && !returnUrl.StartsWith("//") && returnUrl.IndexOf('\\') < 0)
                {
                    Response.Redirect(returnUrl);
                }
                else if (user.Role == AuthGuard.RoleAdmin
                         || user.Role == AuthGuard.RoleNhanVien)
                {
                    Response.Redirect("~/Admin/QLDonHang.aspx");
                }
                else
                {
                    Response.Redirect("~/Default.aspx");
                }
            }
            catch (Exception ex)
            {
                // KHONG hien ex.Message ra nguoi dung - lo cau truc he thong
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowError("Hệ thống đang bận. Vui lòng thử lại sau.");
            }
        }

        protected void btnBoQua_Click(object sender, EventArgs e)
        {
            txtUsername.Text = string.Empty;
            txtPassword.Text = string.Empty;
            pnlError.Visible = false;
            txtUsername.Focus();
        }

        private void ShowError(string message)
        {
            pnlError.Visible = true;
            ltError.Text = ValidationHelper.Clean(message);
            txtPassword.Text = string.Empty;
            txtUsername.Focus();
        }
    }
}
