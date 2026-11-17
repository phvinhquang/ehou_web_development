using System;
using System.Web.UI;
using WebApp.Helpers;

namespace WebApp
{
    /// <summary>
    /// Trang loi dung chung. CHI hien thong bao chung chung,
    /// KHONG bao gio in stack trace hay ex.Message ra day.
    /// </summary>
    public partial class ErrorPage : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            string code = Request.QueryString["code"];

            switch (code)
            {
                case "403":
                    ltCode.Text = "403";
                    ltMessage.Text = "Bạn không có quyền truy cập chức năng này.";
                    break;

                case "404":
                    ltCode.Text = "404";
                    ltMessage.Text = "Không tìm thấy trang bạn yêu cầu.";
                    break;

                default:
                    ltCode.Text = "500";
                    ltMessage.Text = "Hệ thống đang gặp sự cố. Vui lòng thử lại sau.";
                    break;
            }
        }
    }
}
