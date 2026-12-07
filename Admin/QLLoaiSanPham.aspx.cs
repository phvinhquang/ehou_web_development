using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>Quan ly cay loai san pham. CHI Admin.</summary>
    public partial class QLLoaiSanPham : BasePage
    {
        private int MaDangSua
        {
            get { return ViewState["Ma"] == null ? 0 : (int)ViewState["Ma"]; }
            set { ViewState["Ma"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;

            if (!IsPostBack)
            {
                NapLoaiCha();
                LoadData();
            }
        }

        /// <summary>
        /// O chon loai cha CHI liet ke loai GOC - he thong gioi han hai cap.
        /// Khi dang sua, bo chinh no ra khoi danh sach: mot loai khong the la
        /// cha cua chinh no, va neu de lot thi truy van de quy se chay mai.
        /// </summary>
        private void NapLoaiCha()
        {
            ddlCha.Items.Clear();
            ddlCha.Items.Add(new ListItem("(Loại gốc)", "0"));

            foreach (LoaiSanPhamModel l in LoaiSanPhamBLL.GetGoc())
            {
                if (MaDangSua > 0 && l.MaLoai == MaDangSua) continue;
                ddlCha.Items.Add(new ListItem(l.TenLoai, l.MaLoai.ToString()));
            }
        }

        private void LoadData()
        {
            try
            {
                gvLoai.DataSource = LoaiSanPhamBLL.GetAll(false);
                gvLoai.DataBind();
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không tải được danh sách loại sản phẩm.", false);
            }
        }

        /// <summary>Thut dong loai con de luoi hien dung hinh cay.</summary>
        protected void gvLoai_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow) return;

            LoaiSanPhamModel m = e.Row.DataItem as LoaiSanPhamModel;
            if (m == null) return;

            Literal lt = e.Row.FindControl("ltTen") as Literal;
            if (lt == null) return;

            lt.Text = m.Cap == 1
                ? "<span style=\"color:var(--xam-nhat);\">└─</span> "
                  + Server.HtmlEncode(m.TenLoai)
                : "<strong>" + Server.HtmlEncode(m.TenLoai) + "</strong>";
        }

        protected void gvLoai_RowCommand(object sender, GridViewCommandEventArgs e)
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
                bool ok = LoaiSanPhamBLL.Delete(ma, out error);

                if (ok && ma == MaDangSua) XoaForm();
                LoadData();
                ShowMessage(ok ? "Đã xóa loại sản phẩm." : error, ok);
            }
        }

        private void MoSua(int ma)
        {
            LoaiSanPhamModel m = LoaiSanPhamBLL.GetById(ma);
            if (m == null)
            {
                ShowMessage("Không tìm thấy loại sản phẩm.", false);
                return;
            }

            MaDangSua = ma;
            NapLoaiCha();

            ltTieuDeForm.Text = "Sửa loại";
            txtTen.Text = m.TenLoai;
            txtDuongDan.Text = m.DuongDan;
            txtMoTa.Text = m.MoTa;
            txtThuTu.Text = m.ThuTu.ToString();
            chkKichHoat.Checked = m.KichHoat;

            ListItem it = ddlCha.Items.FindByValue(
                m.MaLoaiCha.HasValue ? m.MaLoaiCha.Value.ToString() : "0");
            if (it != null)
            {
                ddlCha.ClearSelection();
                it.Selected = true;
            }
        }

        protected void btnLuu_Click(object sender, EventArgs e)
        {
            Page.Validate("vgLoai");
            if (!Page.IsValid) return;

            int cha, thuTu;
            int.TryParse(ddlCha.SelectedValue, out cha);
            int.TryParse(txtThuTu.Text, out thuTu);

            LoaiSanPhamModel m = new LoaiSanPhamModel
            {
                MaLoai = MaDangSua,
                MaLoaiCha = cha > 0 ? (int?)cha : null,
                TenLoai = txtTen.Text,
                DuongDan = txtDuongDan.Text,
                MoTa = txtMoTa.Text,
                ThuTu = thuTu,
                KichHoat = chkKichHoat.Checked
            };

            string error;

            if (MaDangSua > 0)
            {
                if (!LoaiSanPhamBLL.Update(m, out error))
                {
                    ShowMessage(error, false);
                    return;
                }
                ShowMessage("Đã cập nhật loại sản phẩm.", true);
            }
            else
            {
                if (LoaiSanPhamBLL.Insert(m, out error) <= 0)
                {
                    ShowMessage(error, false);
                    return;
                }
                ShowMessage("Đã thêm loại sản phẩm.", true);
            }

            XoaForm();
            NapLoaiCha();
            LoadData();
        }

        protected void btnBoQua_Click(object sender, EventArgs e)
        {
            XoaForm();
            NapLoaiCha();
        }

        private void XoaForm()
        {
            MaDangSua = 0;
            ltTieuDeForm.Text = "Thêm loại";
            txtTen.Text = string.Empty;
            txtDuongDan.Text = string.Empty;
            txtMoTa.Text = string.Empty;
            txtThuTu.Text = "0";
            chkKichHoat.Checked = true;
            ddlCha.ClearSelection();
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
