using System;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Quan ly linh vuc hoat dong. CHI Admin.
    ///
    /// Trang duoc tat Request Validation trong Web.config vi o noi dung nhan
    /// HTML. Noi dung BAT BUOC di qua HtmlSanitizer.Loc() trong
    /// LinhVucBLL.ChuanBi() truoc khi xuong CSDL.
    /// </summary>
    public partial class QLLinhVuc : BasePage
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
                gvLinhVuc.DataSource = LinhVucBLL.GetAll(false);
                gvLinhVuc.DataBind();
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không tải được danh sách lĩnh vực.", false);
            }
        }

        protected void gvLinhVuc_RowCommand(object sender, GridViewCommandEventArgs e)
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
                bool xoaHan = LinhVucBLL.Delete(ma, out error);

                if (ma == MaDangSua) XoaForm();
                LoadData();
                ShowMessage(xoaHan ? "Đã xóa lĩnh vực." : error, xoaHan);
            }
        }

        private void MoSua(int ma)
        {
            LinhVucModel m = LinhVucBLL.GetById(ma);
            if (m == null)
            {
                ShowMessage("Không tìm thấy lĩnh vực.", false);
                return;
            }

            MaDangSua = ma;
            ltTieuDeForm.Text = "Sửa lĩnh vực";

            txtTen.Text = m.TenLinhVuc;
            txtDuongDan.Text = m.DuongDan;
            txtMoTaNgan.Text = m.MoTaNgan;
            txtNoiDung.Text = m.NoiDung;
            txtThuTu.Text = m.ThuTu.ToString();
            chkKichHoat.Checked = m.KichHoat;
        }

        protected void btnLuu_Click(object sender, EventArgs e)
        {
            Page.Validate("vgLV");
            if (!Page.IsValid) return;

            int thuTu;
            int.TryParse(txtThuTu.Text, out thuTu);

            LinhVucModel m = new LinhVucModel
            {
                MaLinhVuc = MaDangSua,
                TenLinhVuc = txtTen.Text,
                DuongDan = txtDuongDan.Text,
                MoTaNgan = txtMoTaNgan.Text,
                NoiDung = txtNoiDung.Text,
                ThuTu = thuTu,
                KichHoat = chkKichHoat.Checked
            };

            string error;

            if (MaDangSua > 0)
            {
                if (!LinhVucBLL.Update(m, out error))
                {
                    ShowMessage(error, false);
                    return;
                }
                ShowMessage("Đã cập nhật lĩnh vực.", true);
            }
            else
            {
                if (LinhVucBLL.Insert(m, out error) <= 0)
                {
                    ShowMessage(error, false);
                    return;
                }
                ShowMessage("Đã thêm lĩnh vực.", true);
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
            ltTieuDeForm.Text = "Thêm lĩnh vực";
            txtTen.Text = string.Empty;
            txtDuongDan.Text = string.Empty;
            txtMoTaNgan.Text = string.Empty;
            txtNoiDung.Text = string.Empty;
            txtThuTu.Text = "0";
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
