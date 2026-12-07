using System;
using System.Data;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;

namespace WebApp.Admin
{
    /// <summary>
    /// Danh sach don hang cho khu quan tri.
    /// Ca Admin va NhanVien deu vao duoc - xu ly don la viec chinh cua
    /// NhanVien.
    /// </summary>
    public partial class QLDonHang : BasePage
    {
        private int Trang
        {
            get { return ViewState["Trang"] == null ? 1 : (int)ViewState["Trang"]; }
            set { ViewState["Trang"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            /* Master page da chan nguoi khong phai Admin/NhanVien, nhung trang
               van tu kiem lai: duong dan go tay van vao duoc neu master page
               bi sua sai o mot ban cap nhat nao do. */
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin, AuthGuard.RoleNhanVien)) return;

            if (!IsPostBack)
            {
                NapTongQuan();
                LoadData();
            }
        }

        private void NapTongQuan()
        {
            try
            {
                DataRow r = BaoCaoBLL.TongQuan();
                if (r == null) return;

                ltChoXacNhan.Text = Convert.ToString(r["DonChoXacNhan"]);
                ltDaGiao.Text = Convert.ToString(r["DonDaGiao"]);
                ltDaHuy.Text = Convert.ToString(r["DonDaHuy"]);

                /* So don dang giao khong co trong bao cao tong quan - dem
                   rieng bang mot lan goi danh sach voi trang thai 3. */
                int tong;
                DonHangBLL.GetPaged(DonHangBLL.TT_DANG_GIAO, null, null, null,
                                    1, 1, out tong);
                ltDangGiao.Text = tong.ToString();
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
            }
        }

        private int? LocTrangThai()
        {
            int tt;
            return int.TryParse(ddlTrangThai.SelectedValue, out tt) ? (int?)tt : null;
        }

        private DateTime? DocNgay(TextBox o)
        {
            DateTime d;
            return DateTime.TryParse(o.Text, out d) ? (DateTime?)d : null;
        }

        private void LoadData()
        {
            try
            {
                int tong;
                DataTable dt = DonHangBLL.GetPaged(
                    LocTrangThai(), txtTuKhoa.Text,
                    DocNgay(txtTuNgay), DocNgay(txtDenNgay),
                    Trang, DonHangBLL.CO_TRANG_MAC_DINH, out tong);

                gvDon.DataSource = dt;
                gvDon.DataBind();

                pnlTrong.Visible = dt.Rows.Count == 0;

                int soTrang = (tong + DonHangBLL.CO_TRANG_MAC_DINH - 1)
                              / DonHangBLL.CO_TRANG_MAC_DINH;
                if (soTrang < 1) soTrang = 1;

                pnlPager.Visible = soTrang > 1;
                ltTrang.Text = "Trang " + Trang + " / " + soTrang
                               + " (" + tong + " đơn)";
                lbPrev.Enabled = Trang > 1;
                lbNext.Enabled = Trang < soTrang;
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không tải được danh sách đơn hàng.", false);
            }
        }

        protected void gvDon_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Xem") return;

            int ma;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out ma)) return;

            Response.Redirect("~/Admin/ChiTietDon.aspx?id=" + ma, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        protected void btnLoc_Click(object sender, EventArgs e)
        {
            Trang = 1;
            LoadData();
        }

        protected void ddlLoc_SelectedIndexChanged(object sender, EventArgs e)
        {
            Trang = 1;
            LoadData();
        }

        protected void lbPrev_Click(object sender, EventArgs e)
        {
            if (Trang > 1) Trang--;
            LoadData();
        }

        protected void lbNext_Click(object sender, EventArgs e)
        {
            Trang++;
            LoadData();
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
