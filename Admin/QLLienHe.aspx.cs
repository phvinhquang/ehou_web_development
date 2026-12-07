using System;
using System.Data;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Tra loi lien he khach hang. Ca Admin va NhanVien deu lam duoc - day la
    /// mot trong hai viec chinh cua NhanVien.
    /// </summary>
    public partial class QLLienHe : BasePage
    {
        private int Trang
        {
            get { return ViewState["Trang"] == null ? 1 : (int)ViewState["Trang"]; }
            set { ViewState["Trang"] = value; }
        }

        private int MaDangSua
        {
            get { return ViewState["Ma"] == null ? 0 : (int)ViewState["Ma"]; }
            set { ViewState["Ma"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin, AuthGuard.RoleNhanVien)) return;

            if (!IsPostBack) LoadData();
        }

        private int? LocTrangThai()
        {
            int tt;
            return int.TryParse(ddlTrangThai.SelectedValue, out tt) ? (int?)tt : null;
        }

        private void LoadData()
        {
            try
            {
                int tong;
                DataTable dt = LienHeBLL.GetPaged(LocTrangThai(), txtTuKhoa.Text,
                                                  Trang, 20, out tong);

                gvLienHe.DataSource = dt;
                gvLienHe.DataBind();

                pnlTrong.Visible = dt.Rows.Count == 0;

                int soTrang = (tong + 19) / 20;
                if (soTrang < 1) soTrang = 1;

                pnlPager.Visible = soTrang > 1;
                ltTrang.Text = "Trang " + Trang + " / " + soTrang
                               + " (" + tong + " liên hệ)";
                lbPrev.Enabled = Trang > 1;
                lbNext.Enabled = Trang < soTrang;
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không tải được danh sách liên hệ.", false);
            }
        }

        protected void gvLienHe_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "TraLoi") return;

            int ma;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out ma)) return;

            MoTraLoi(ma);
        }

        private void MoTraLoi(int ma)
        {
            LienHeModel m = LienHeBLL.GetById(ma);
            if (m == null)
            {
                ShowMessage("Không tìm thấy liên hệ.", false);
                return;
            }

            MaDangSua = ma;

            ltHoTen.Text = Server.HtmlEncode(m.HoTen);
            ltEmail.Text = Server.HtmlEncode(m.Email);
            ltDienThoai.Text = string.IsNullOrEmpty(m.DienThoai)
                               ? "—" : Server.HtmlEncode(m.DienThoai);
            ltChuDe.Text = Server.HtmlEncode(m.ChuDe);
            ltNoiDung.Text = Server.HtmlEncode(m.NoiDung).Replace("\n", "<br />");
            ltNgayGui.Text = m.NgayGui.ToString("dd/MM/yyyy HH:mm");

            txtPhanHoi.Text = m.PhanHoi;
            pnlTraLoi.Visible = true;
        }

        protected void btnLuuPhanHoi_Click(object sender, EventArgs e)
        {
            if (MaDangSua <= 0) return;

            string error;
            bool ok = LienHeBLL.TraLoi(MaDangSua, txtPhanHoi.Text,
                                       AuthGuard.CurrentUserId, out error);

            if (ok)
            {
                pnlTraLoi.Visible = false;
                MaDangSua = 0;
                ShowMessage("Đã lưu phản hồi.", true);
            }
            else
            {
                MoTraLoi(MaDangSua);
                ShowMessage(error, false);
            }

            LoadData();
        }

        protected void btnDongLienHe_Click(object sender, EventArgs e)
        {
            if (MaDangSua <= 0) return;

            string error;
            bool ok = LienHeBLL.DoiTrangThai(MaDangSua, LienHeBLL.TT_DA_DONG,
                                             AuthGuard.CurrentUserId, out error);

            pnlTraLoi.Visible = false;
            MaDangSua = 0;
            LoadData();

            ShowMessage(ok ? "Đã đánh dấu liên hệ là đã đóng." : error, ok);
        }

        protected void btnDong_Click(object sender, EventArgs e)
        {
            pnlTraLoi.Visible = false;
            MaDangSua = 0;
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

        /// <summary>Cat bot noi dung dai de luoi khong bi keo cao.</summary>
        protected string RutGon(object s, int dai)
        {
            string t = s == null ? string.Empty : s.ToString();
            if (t.Length > dai) t = t.Substring(0, dai) + "…";
            return Server.HtmlEncode(t);
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
