using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Pages;

namespace WebApp.Admin
{
    public partial class ThongKeLoai : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;

            if (!IsPostBack)
            {
                LoadData();
            }

        }

        private void LoadData()
        {
            try
            {
                DataTable thongKeLoaiSanPham = LoaiSanPhamBLL.ThongKe();
                gvThongKeLoaiSanPham.DataSource = thongKeLoaiSanPham;
                gvThongKeLoaiSanPham.DataBind();
                pnlThongKeLoaiSanPham.Visible = thongKeLoaiSanPham.Rows.Count == 0;
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không tải được báo cáo.", false);
            }
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}