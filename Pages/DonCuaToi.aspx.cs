using System;
using System.Collections.Generic;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Don hang cua khach dang dang nhap.
    ///
    /// sp_DonHang_GetByKhachHang loc theo MaKhachHang, nen khach chi thay don
    /// cua chinh minh. Dieu kien nam trong cau truy van chu khong o giao dien.
    /// </summary>
    public partial class DonCuaToi : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            /* Bat buoc dang nhap. Khach dat hang khong dang nhap thi tra cuu
               bang ma don o trang TraCuuDon.aspx. */
            if (!AuthGuard.IsLoggedIn)
            {
                Response.Redirect("~/Login.aspx?ReturnUrl="
                    + Server.UrlEncode(Request.RawUrl), false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack) LoadData();
        }

        private void LoadData()
        {
            try
            {
                List<DonHangModel> ds =
                    DonHangBLL.GetByKhachHang(AuthGuard.CurrentUserId);

                rptDon.DataSource = ds;
                rptDon.DataBind();

                pnlTrong.Visible = ds.Count == 0;
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                pnlMessage.Visible = true;
                pnlMessage.CssClass = "tp-alert tp-alert-error";
                ltMessage.Text = ValidationHelper.Clean(
                    "Không tải được danh sách đơn hàng. Vui lòng thử lại.");
            }
        }
    }
}
