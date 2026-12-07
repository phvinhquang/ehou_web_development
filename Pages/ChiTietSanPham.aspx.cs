using System;
using System.Collections.Generic;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    public partial class ChiTietSanPham : BasePage
    {
        private int MaSanPham
        {
            get { return ViewState["Ma"] == null ? 0 : (int)ViewState["Ma"]; }
            set { ViewState["Ma"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (!NapSanPham()) return;

                /* Dem luot xem MOT LAN moi lan tai trang, khong dem lai o
                   postback: bam "Thêm vào giỏ" khong phai la mot luot xem. */
                SanPhamBLL.TangLuotXem(MaSanPham);
            }
        }

        /// <summary>
        /// Nap san pham theo tham so tren duong dan. Nhan CA duong dan chu
        /// (?sp=bien-tan-22-kw) va ma so (?sp=12) de lien ket cu van mo duoc.
        /// </summary>
        private bool NapSanPham()
        {
            string tham = Request.QueryString["sp"];

            if (string.IsNullOrWhiteSpace(tham))
            {
                KhongThay();
                return false;
            }

            try
            {
                SanPhamModel m;
                int ma;

                /* Ca hai duong deu CHI tra ve san pham DANG BAN. Khach sua so
                   tren duong dan cung khong xem duoc san pham dang an hay
                   ngung ban - day la cho thuc hien dieu do. */
                if (int.TryParse(tham, out ma) && ma > 0)
                {
                    m = SanPhamBLL.GetById(ma);
                    if (m != null && m.TrangThai != SanPhamBLL.TT_DANG_BAN) m = null;
                }
                else
                {
                    m = SanPhamBLL.GetByDuongDan(tham);
                }

                if (m == null)
                {
                    KhongThay();
                    return false;
                }

                MaSanPham = m.MaSanPham;
                HienSanPham(m);
                NapCungLoai(m);
                return true;
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                pnlSanPham.Visible = false;
                ShowMessage("Không tải được sản phẩm. Vui lòng thử lại sau.", false);
                return false;
            }
        }

        private void KhongThay()
        {
            pnlSanPham.Visible = false;
            ShowMessage("Không tìm thấy sản phẩm, hoặc sản phẩm không còn được bán.",
                        false);
        }

        private void HienSanPham(SanPhamModel m)
        {
            ltPageTitle.Text = Server.HtmlEncode(m.TenSanPham) + " – Tân Phát";
            ltTen.Text = Server.HtmlEncode(m.TenSanPham);
            ltMoTaNgan.Text = Server.HtmlEncode(m.MoTaNgan);
            ltSKU.Text = Server.HtmlEncode(m.MaSKU);
            ltLoai.Text = Server.HtmlEncode(m.TenLoai);
            ltLoai2.Text = Server.HtmlEncode(m.TenLoai);

            ltGia.Text = HienThi.Tien(m.GiaBan);
            ltGiaGoc.Text = HienThi.GiaGoc(m.GiaKhuyenMai, m.DonGia);
            ltKho.Text = Server.HtmlEncode(HienThi.NhanKho(m.LaDichVu, m.TonKho));

            if (!string.IsNullOrEmpty(m.TenLinhVuc))
            {
                ltLinhVuc.Text = Server.HtmlEncode(m.TenLinhVuc);
                phLinhVuc.Visible = true;
            }

            /* Ket xuat HTML NGUYEN VAN - xem chu thich trong .aspx.
               Loc lai mot lan nua o day: du lieu trong CSDL da duoc loc luc
               ghi, nhung loc lai khi doc thi mot ban ghi cu tu truoc khi co
               bo loc cung khong gay hai. */
            ltNoiDung.Text = HtmlSanitizer.Loc(m.NoiDung);

            ltAnh.Text = AnhHelper.The(m.AnhDaiDien, m.TenSanPham, true);

            ltBreadcrumb.Text = " › <a href=\""
                + ResolveUrl("~/Pages/DanhSachSanPham.aspx?loai="
                             + Server.UrlEncode(m.DuongDanLoai))
                + "\">" + Server.HtmlEncode(m.TenLoai) + "</a> › "
                + Server.HtmlEncode(m.TenSanPham);

            /* Hang hoa het kho thi khong cho them vao gio. Day CHI la tien
               loi cho nguoi dung: phep kiem that nam trong GioHangBLL va
               trong sp_DonHang_DatHang. */
            bool hetHang = !m.LaDichVu && (!m.TonKho.HasValue || m.TonKho.Value <= 0);
            pnlMua.Visible = !hetHang;
            pnlHetHang.Visible = hetHang;

            if (!hetHang && !m.LaDichVu && m.TonKho.HasValue)
            {
                /* Chan ngay o thuoc tinh max de nguoi dung khong go duoc so
                   lon hon ton kho. Gia tri nay van sua duoc tu phia trinh
                   duyet, nen khong duoc coi la bien phap an toan. */
                txtSoLuong.Attributes["max"] = m.TonKho.Value.ToString();
            }
            txtSoLuong.Attributes["min"] = "1";
        }

        private void NapCungLoai(SanPhamModel m)
        {
            try
            {
                int tong;
                List<SanPhamModel> ds = SanPhamBLL.GetDangBan(
                    m.MaLoai, null, null, null, null, "Moi", 1, 5, out tong);

                /* Bo chinh san pham dang xem khoi danh sach cung loai */
                List<SanPhamModel> khac = new List<SanPhamModel>();
                foreach (SanPhamModel x in ds)
                {
                    if (x.MaSanPham != m.MaSanPham) khac.Add(x);
                }
                if (khac.Count > 4) khac.RemoveRange(4, khac.Count - 4);

                if (khac.Count == 0) return;

                rptCungLoai.DataSource = khac;
                rptCungLoai.DataBind();
                pnlCungLoai.Visible = true;
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
            }
        }

        protected void btnThemGio_Click(object sender, EventArgs e)
        {
            if (MaSanPham <= 0)
            {
                ShowMessage("Không xác định được sản phẩm.", false);
                return;
            }

            int sl;
            if (!int.TryParse(txtSoLuong.Text, out sl) || sl < 1)
            {
                ShowMessage("Số lượng phải là một số lớn hơn 0.", false);
                return;
            }

            string error;
            if (!GioHangBLL.Them(MaSanPham, sl, out error))
            {
                ShowMessage(error, false);
                return;
            }

            ShowMessage("Đã thêm vào giỏ hàng. Giỏ đang có "
                        + GioHangBLL.SoMatHang + " mặt hàng.", true);
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
