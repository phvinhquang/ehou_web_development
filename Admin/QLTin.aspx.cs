using System;
using System.Data;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Quan ly tin tuc va chuyen muc tin. CHI Admin.
    /// Gop hai thu vao mot trang vi chuyen muc tin chi co vai dong, tach ra
    /// mot trang rieng chi de nguoi dung phai bam qua bam lai.
    /// </summary>
    public partial class QLTin : BasePage
    {
        private int Trang
        {
            get { return ViewState["Trang"] == null ? 1 : (int)ViewState["Trang"]; }
            set { ViewState["Trang"] = value; }
        }

        private int MaCMDangSua
        {
            get { return ViewState["MaCM"] == null ? 0 : (int)ViewState["MaCM"]; }
            set { ViewState["MaCM"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;

            if (!IsPostBack)
            {
                NapChuyenMuc();
                LoadData();
                LoadChuyenMuc();
            }
        }

        private void NapChuyenMuc()
        {
            ddlChuyenMuc.Items.Clear();
            ddlChuyenMuc.Items.Add(new ListItem("Tất cả", string.Empty));

            foreach (ChuyenMucTinModel c in TinBLL.GetChuyenMuc(false))
            {
                ddlChuyenMuc.Items.Add(new ListItem(c.TenChuyenMuc,
                                                    c.MaChuyenMuc.ToString()));
            }
        }

        private void LoadData()
        {
            try
            {
                int cm;
                int? maCM = int.TryParse(ddlChuyenMuc.SelectedValue, out cm)
                            ? (int?)cm : null;

                int tt;
                int? trangThai = int.TryParse(ddlTrangThai.SelectedValue, out tt)
                                 ? (int?)tt : null;

                int tong;
                DataTable dt = TinBLL.GetPaged(maCM, trangThai, txtTuKhoa.Text,
                                               Trang, 20, out tong);

                gvTin.DataSource = dt;
                gvTin.DataBind();

                pnlTrong.Visible = dt.Rows.Count == 0;

                int soTrang = (tong + 19) / 20;
                if (soTrang < 1) soTrang = 1;

                pnlPager.Visible = soTrang > 1;
                ltTrang.Text = "Trang " + Trang + " / " + soTrang
                               + " (" + tong + " bài)";
                lbPrev.Enabled = Trang > 1;
                lbNext.Enabled = Trang < soTrang;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowMessage("Không tải được danh sách bài viết.", false);
            }
        }

        private void LoadChuyenMuc()
        {
            try
            {
                gvChuyenMuc.DataSource = TinBLL.GetChuyenMuc(false);
                gvChuyenMuc.DataBind();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
            }
        }

        protected void gvTin_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Xoa") return;

            int ma;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out ma)) return;

            string error;
            bool ok = TinBLL.Delete(ma, out error);

            LoadData();
            ShowMessage(ok ? "Đã xóa bài viết." : error, ok);
        }

        protected void gvChuyenMuc_RowCommand(object sender,
                                              GridViewCommandEventArgs e)
        {
            int ma;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out ma)) return;

            if (e.CommandName == "SuaCM")
            {
                ChuyenMucTinModel c = TinBLL.GetChuyenMucById(ma);
                if (c == null) return;

                MaCMDangSua = ma;
                txtTenCM.Text = c.TenChuyenMuc;
                txtDuongDanCM.Text = c.DuongDan;
                txtThuTuCM.Text = c.ThuTu.ToString();
                chkKichHoatCM.Checked = c.KichHoat;
            }
            else if (e.CommandName == "XoaCM")
            {
                string error;
                bool ok = TinBLL.DeleteChuyenMuc(ma, out error);

                if (ma == MaCMDangSua) XoaFormCM();
                NapChuyenMuc();
                LoadChuyenMuc();
                ShowMessage(ok ? "Đã xóa chuyên mục." : error, ok);
            }
        }

        protected void btnLuuCM_Click(object sender, EventArgs e)
        {
            int thuTu;
            int.TryParse(txtThuTuCM.Text, out thuTu);

            ChuyenMucTinModel c = new ChuyenMucTinModel
            {
                MaChuyenMuc = MaCMDangSua,
                TenChuyenMuc = txtTenCM.Text,
                DuongDan = txtDuongDanCM.Text,
                ThuTu = thuTu,
                KichHoat = chkKichHoatCM.Checked
            };

            string error;
            bool ok = MaCMDangSua > 0
                      ? TinBLL.UpdateChuyenMuc(c, out error)
                      : TinBLL.InsertChuyenMuc(c, out error) > 0;

            if (ok)
            {
                XoaFormCM();
                NapChuyenMuc();
                LoadChuyenMuc();
                ShowMessage("Đã lưu chuyên mục.", true);
            }
            else
            {
                ShowMessage(error, false);
            }
        }

        protected void btnThemCM_Click(object sender, EventArgs e)
        {
            XoaFormCM();
        }

        private void XoaFormCM()
        {
            MaCMDangSua = 0;
            txtTenCM.Text = string.Empty;
            txtDuongDanCM.Text = string.Empty;
            txtThuTuCM.Text = "0";
            chkKichHoatCM.Checked = true;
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
            pnlMessage.CssClass = success ? "alert alert-ok" : "alert alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
