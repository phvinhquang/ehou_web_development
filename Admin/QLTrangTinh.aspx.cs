using System;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Quan ly trang gioi thieu tinh. CHI Admin.
    /// Trang duoc tat Request Validation trong Web.config vi o noi dung nhan
    /// HTML; noi dung di qua HtmlSanitizer.Loc() trong TrangTinhBLL.ChuanBi().
    /// </summary>
    public partial class QLTrangTinh : BasePage
    {
        private int MaDangSua
        {
            get { return ViewState["Ma"] == null ? 0 : (int)ViewState["Ma"]; }
            set { ViewState["Ma"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;

            if (!IsPostBack) LoadData();
        }

        private void LoadData()
        {
            try
            {
                gvTrang.DataSource = TrangTinhBLL.GetAll(false);
                gvTrang.DataBind();
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không tải được danh sách trang.", false);
            }
        }

        protected void gvTrang_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int ma;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out ma)) return;

            if (e.CommandName == "Sua")
            {
                MoSua(ma);
            }
            else if (e.CommandName == "Xoa")
            {
                string error;
                bool ok = TrangTinhBLL.Delete(ma, out error);

                if (ma == MaDangSua) XoaForm();
                LoadData();
                ShowMessage(ok ? "Đã xóa trang." : error, ok);
            }
        }

        private void MoSua(int ma)
        {
            TrangTinhModel m = TrangTinhBLL.GetById(ma);
            if (m == null)
            {
                ShowMessage("Không tìm thấy trang.", false);
                return;
            }

            MaDangSua = ma;
            ltTieuDeForm.Text = "Sửa trang";

            txtTieuDe.Text = m.TieuDe;
            txtDuongDan.Text = m.DuongDan;
            txtNoiDung.Text = m.NoiDung;
            txtThuTu.Text = m.ThuTu.ToString();
            chkHienMenu.Checked = m.HienMenu;
            chkKichHoat.Checked = m.KichHoat;
        }

        protected void btnLuu_Click(object sender, EventArgs e)
        {
            Page.Validate("vgTrang");
            if (!Page.IsValid) return;

            int thuTu;
            int.TryParse(txtThuTu.Text, out thuTu);

            TrangTinhModel m = new TrangTinhModel
            {
                MaTrang = MaDangSua,
                TieuDe = txtTieuDe.Text,
                DuongDan = txtDuongDan.Text,
                NoiDung = txtNoiDung.Text,
                ThuTu = thuTu,
                HienMenu = chkHienMenu.Checked,
                KichHoat = chkKichHoat.Checked
            };

            string error;

            if (MaDangSua > 0)
            {
                if (!TrangTinhBLL.Update(m, out error))
                {
                    ShowMessage(error, false);
                    return;
                }
                ShowMessage("Đã cập nhật trang.", true);
            }
            else
            {
                if (TrangTinhBLL.Insert(m, out error) <= 0)
                {
                    ShowMessage(error, false);
                    return;
                }
                ShowMessage("Đã thêm trang.", true);
            }

            XoaForm();
            LoadData();
        }

        protected void btnBoQua_Click(object sender, EventArgs e)
        {
            XoaForm();
        }

        private void XoaForm()
        {
            MaDangSua = 0;
            ltTieuDeForm.Text = "Thêm trang";
            txtTieuDe.Text = string.Empty;
            txtDuongDan.Text = string.Empty;
            txtNoiDung.Text = string.Empty;
            txtThuTu.Text = "0";
            chkHienMenu.Checked = true;
            chkKichHoat.Checked = true;
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
