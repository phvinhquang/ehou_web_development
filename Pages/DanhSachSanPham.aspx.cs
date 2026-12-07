using System;
using System.Collections.Generic;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Danh sach san pham. Mot trang phuc vu ba duong vao: theo loai
    /// (?loai=), theo tu khoa (?q=) va xem tat ca.
    /// </summary>
    public partial class DanhSachSanPham : BasePage
    {
        private int Trang
        {
            get { return ViewState["Trang"] == null ? 1 : (int)ViewState["Trang"]; }
            set { ViewState["Trang"] = value; }
        }

        private int? MaLoai
        {
            get { return (int?)ViewState["MaLoai"]; }
            set { ViewState["MaLoai"] = value; }
        }

        private int TongSo
        {
            get { return ViewState["TongSo"] == null ? 0 : (int)ViewState["TongSo"]; }
            set { ViewState["TongSo"] = value; }
        }

        /// <summary>Loai dang mo, de danh dau tren danh muc ben canh.</summary>
        protected int MaLoaiDangMo
        {
            get { return MaLoai.HasValue ? MaLoai.Value : 0; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                NapDanhMuc();
                DocThamSo();
                LoadData();
            }
        }

        private void NapDanhMuc()
        {
            try
            {
                /* Chi loai DANG KICH HOAT: loai bi tat khong con hien tren
                   danh muc, nhung san pham cua no van con trong CSDL. */
                rptLoai.DataSource = LoaiSanPhamBLL.GetAll(true);
                rptLoai.DataBind();
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
            }
        }

        /// <summary>
        /// Doc tham so tren duong dan. Loai duoc tra theo DUONG DAN CHU chu
        /// khong theo ma so: /Pages/DanhSachSanPham.aspx?loai=bien-tan de doc
        /// va de chia se hon ?loai=7.
        /// </summary>
        private void DocThamSo()
        {
            string loai = Request.QueryString["loai"];
            string q = Request.QueryString["q"];

            ltTieuDe.Text = "Sản phẩm và dịch vụ";
            ltPageTitle.Text = "Sản phẩm – Tân Phát";
            ltBreadcrumb.Text = " › Sản phẩm";

            if (!string.IsNullOrWhiteSpace(loai))
            {
                LoaiSanPhamModel l = LoaiSanPhamBLL.GetByDuongDan(loai);
                if (l == null)
                {
                    ShowMessage("Không tìm thấy loại sản phẩm.", false);
                    return;
                }

                MaLoai = l.MaLoai;
                ltTieuDe.Text = Server.HtmlEncode(l.TenLoai);
                ltPageTitle.Text = l.TenLoai + " – Tân Phát";

                ltBreadcrumb.Text = " › <a href=\""
                    + ResolveUrl("~/Pages/DanhSachSanPham.aspx") + "\">Sản phẩm</a> › "
                    + Server.HtmlEncode(l.TenLoai);
                return;
            }

            if (!string.IsNullOrWhiteSpace(q))
            {
                txtTuKhoa.Text = q;
                ltTieuDe.Text = "Kết quả tìm: " + Server.HtmlEncode(q);
                ltPageTitle.Text = "Tìm kiếm – Tân Phát";
                ltBreadcrumb.Text = " › Tìm kiếm";
            }
        }

        private void LoadData()
        {
            try
            {
                bool? laDichVu = null;
                if (ddlNhom.SelectedValue == "0") laDichVu = false;
                else if (ddlNhom.SelectedValue == "1") laDichVu = true;

                int tong;
                List<SanPhamModel> ds = SanPhamBLL.GetDangBan(
                    MaLoai, laDichVu, txtTuKhoa.Text, null, null,
                    ddlSap.SelectedValue, Trang,
                    SanPhamBLL.CO_TRANG_MAC_DINH, out tong);

                TongSo = tong;

                rptSanPham.DataSource = ds;
                rptSanPham.DataBind();

                pnlTrong.Visible = ds.Count == 0;

                ltDemKetQua.Text = tong == 0
                    ? string.Empty
                    : tong + " sản phẩm";

                HienPhanTrang(tong);
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không tải được danh sách sản phẩm.", false);
            }
        }

        private void HienPhanTrang(int tong)
        {
            int soTrang = (tong + SanPhamBLL.CO_TRANG_MAC_DINH - 1)
                          / SanPhamBLL.CO_TRANG_MAC_DINH;
            if (soTrang < 1) soTrang = 1;

            pnlPager.Visible = soTrang > 1;
            ltTrang.Text = "Trang " + Trang + " / " + soTrang;

            lbPrev.Enabled = Trang > 1;
            lbNext.Enabled = Trang < soTrang;
        }

        protected void btnLoc_Click(object sender, EventArgs e)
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

        /// <summary>
        /// Lop CSS cho mot muc tren danh muc: thut dong voi loai con, danh
        /// dau muc dang mo.
        /// </summary>
        protected string LopLoai(object cap, object maLoai)
        {
            string lop = Convert.ToInt32(cap) == 1 ? "con" : string.Empty;

            if (Convert.ToInt32(maLoai) == MaLoaiDangMo)
            {
                lop = (lop + " dang").Trim();
            }
            return lop;
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
