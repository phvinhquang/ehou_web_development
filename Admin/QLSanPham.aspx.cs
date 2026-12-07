using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Quan ly san pham. CHI Admin - NhanVien khong sua danh muc san pham.
    /// </summary>
    public partial class QLSanPham : BasePage
    {
        private int Trang
        {
            get { return ViewState["Trang"] == null ? 1 : (int)ViewState["Trang"]; }
            set { ViewState["Trang"] = value; }
        }

        private string SapTheo
        {
            get { return (string)(ViewState["Sap"] ?? "NgayTao"); }
            set { ViewState["Sap"] = value; }
        }

        private bool TangDan
        {
            get { return ViewState["Tang"] != null && (bool)ViewState["Tang"]; }
            set { ViewState["Tang"] = value; }
        }

        /// <summary>Ma san pham dang duoc tick, giu qua postback.</summary>
        private List<int> DaChon
        {
            get
            {
                List<int> ds = ViewState["Chon"] as List<int>;
                if (ds == null)
                {
                    ds = new List<int>();
                    ViewState["Chon"] = ds;
                }
                return ds;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;

            if (!IsPostBack)
            {
                NapLoai();
                LoadData();
            }
        }

        private void NapLoai()
        {
            ddlLoai.Items.Clear();
            ddlLoai.Items.Add(new ListItem("Tất cả", string.Empty));

            foreach (LoaiSanPhamModel l in LoaiSanPhamBLL.GetAll(false))
            {
                /* Thut dong loai con bang dau gach de o chon hien dung hinh cay */
                string ten = l.Cap == 1 ? "— " + l.TenLoai : l.TenLoai;
                ddlLoai.Items.Add(new ListItem(ten, l.MaLoai.ToString()));
            }
        }

        private void LoadData()
        {
            try
            {
                int ma;
                int? maLoai = int.TryParse(ddlLoai.SelectedValue, out ma)
                              ? (int?)ma : null;

                byte tt;
                byte? trangThai = byte.TryParse(ddlTrangThai.SelectedValue, out tt)
                                  ? (byte?)tt : null;

                bool? laDichVu = null;
                if (ddlNhom.SelectedValue == "0") laDichVu = false;
                else if (ddlNhom.SelectedValue == "1") laDichVu = true;

                int tong;
                DataTable dt = SanPhamBLL.GetPaged(maLoai, trangThai, laDichVu,
                                                   txtTuKhoa.Text, SapTheo, TangDan,
                                                   Trang, 20, out tong);

                gvSanPham.DataSource = dt;
                gvSanPham.DataBind();

                pnlTrong.Visible = dt.Rows.Count == 0;

                int soTrang = (tong + 19) / 20;
                if (soTrang < 1) soTrang = 1;

                pnlPager.Visible = soTrang > 1 || dt.Rows.Count > 0;
                ltTrang.Text = "Trang " + Trang + " / " + soTrang
                               + " (" + tong + " sản phẩm)";
                lbPrev.Enabled = Trang > 1;
                lbNext.Enabled = Trang < soTrang;

                HienBulk();
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không tải được danh sách sản phẩm.", false);
            }
        }

        /// <summary>
        /// Doc cac o tick tren trang hien tai va gop vao danh sach da chon.
        ///
        /// Phai doc tay chu khong dua vao ViewState cua CheckBox: GridView
        /// dung lai control giua cac trang, nen tick o trang 1 roi sang trang 2
        /// se bi hieu nham thanh tick dong tuong ung o trang 2.
        /// </summary>
        private void DocOTick()
        {
            foreach (GridViewRow r in gvSanPham.Rows)
            {
                if (r.RowType != DataControlRowType.DataRow) continue;

                object khoa = gvSanPham.DataKeys[r.RowIndex].Value;
                if (khoa == null) continue;

                CheckBox chk = r.FindControl("chkChon") as CheckBox;
                if (chk == null) continue;

                int ma = Convert.ToInt32(khoa);
                if (chk.Checked && !DaChon.Contains(ma)) DaChon.Add(ma);
                else if (!chk.Checked && DaChon.Contains(ma)) DaChon.Remove(ma);
            }
        }

        private void HienBulk()
        {
            pnlBulk.Visible = DaChon.Count > 0;
            ltSoChon.Text = DaChon.Count.ToString();
        }

        protected void btnChon_Click(object sender, EventArgs e)
        {
            DocOTick();
            HienBulk();
        }

        protected void btnBatNoiBat_Click(object sender, EventArgs e)
        {
            DoiNoiBat(true);
        }

        protected void btnTatNoiBat_Click(object sender, EventArgs e)
        {
            DoiNoiBat(false);
        }

        private void DoiNoiBat(bool noiBat)
        {
            DocOTick();

            if (DaChon.Count == 0)
            {
                ShowMessage("Chưa chọn sản phẩm nào.", false);
                return;
            }

            int n = SanPhamBLL.SetNoiBat(DaChon, noiBat);
            DaChon.Clear();

            LoadData();
            ShowMessage("Đã cập nhật " + n + " sản phẩm.", true);
        }

        protected void gvSanPham_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Xoa") return;

            int ma;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out ma)) return;

            string error;
            bool xoaHan = SanPhamBLL.Delete(ma, out error);

            LoadData();
            ShowMessage(error, xoaHan);
        }

        protected void gvSanPham_Sorting(object sender, GridViewSortEventArgs e)
        {
            string cot = SapTheo;
            bool giam = !TangDan;

            GridHelper.DoiChieu(e, ref cot, ref giam);

            /* Doi chieu voi danh sach trang truoc khi dua xuong ORDER BY */
            if (!SanPhamBLL.CotHopLe(cot)) return;

            SapTheo = cot;
            TangDan = !giam;
            LoadData();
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
            DocOTick();
            if (Trang > 1) Trang--;
            LoadData();
        }

        protected void lbNext_Click(object sender, EventArgs e)
        {
            DocOTick();
            Trang++;
            LoadData();
        }

        /// <summary>Hien ton kho, dich vu thi ghi ro thay vi de trong.</summary>
        protected string HienKho(object laDichVu, object tonKho)
        {
            if (laDichVu != null && Convert.ToBoolean(laDichVu)) return "Dịch vụ";
            if (tonKho == null || tonKho == DBNull.Value) return "—";

            int n = Convert.ToInt32(tonKho);
            return n <= 0
                   ? "<strong style=\"color:var(--do);\">0</strong>"
                   : n.ToString();
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
