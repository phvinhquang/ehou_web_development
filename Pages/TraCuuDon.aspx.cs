using System;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Tra cuu don bang MA DON CONG KHAI, khong can dang nhap.
    ///
    /// Ma don la mot chuoi ngau nhien chu KHONG phai so tu tang: dung so tu
    /// tang thi doan so ke tiep la xem duoc don cua nguoi khac. Xem chu thich
    /// trong sp_DonHang_DatHang.
    ///
    /// Trang nay dung sp_DonHang_GetByMaHienThi - thu tuc do KHONG tra ve
    /// email va ghi chu: ai co ma don cung xem duoc, nen chi hien vua du de
    /// khach doi chieu don cua minh.
    /// </summary>
    public partial class TraCuuDon : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            /* Cho phep mo thang bang duong dan ?ma=... - trang ThanhToan dua
               khach sang day ngay sau khi dat hang xong. */
            string ma = Request.QueryString["ma"];
            if (!string.IsNullOrWhiteSpace(ma))
            {
                txtMaDon.Text = ma.Trim();
                TraCuu(ma);
            }
        }

        protected void btnTraCuu_Click(object sender, EventArgs e)
        {
            TraCuu(txtMaDon.Text);
        }

        private void TraCuu(string ma)
        {
            pnlKetQua.Visible = false;

            if (string.IsNullOrWhiteSpace(ma))
            {
                ShowMessage("Vui lòng nhập mã đơn hàng.", false);
                return;
            }

            try
            {
                DonHangModel don = DonHangBLL.GetByMaHienThi(ma);

                if (don == null)
                {
                    /* Bao chung chung: khong noi "ma sai dinh dang" hay "ma
                       khong ton tai" rieng biet, de khong giup ai do do dan
                       ma don bang cach thu. */
                    ShowMessage("Không tìm thấy đơn hàng với mã này. "
                                + "Vui lòng kiểm tra lại mã đơn.", false);
                    return;
                }

                HienDon(don);
                pnlMessage.Visible = false;
                pnlKetQua.Visible = true;
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không tra cứu được đơn hàng. Vui lòng thử lại.", false);
            }
        }

        private void HienDon(DonHangModel d)
        {
            ltMaDon.Text = Server.HtmlEncode(d.MaDonHienThi);
            ltTrangThai.Text = HienThi.NhanTrangThaiDon(d.TrangThai);
            ltNgayDat.Text = d.NgayDat.ToString("dd/MM/yyyy HH:mm");
            ltHoTen.Text = Server.HtmlEncode(d.HoTen);
            ltDienThoai.Text = Server.HtmlEncode(d.DienThoai);
            ltDiaChi.Text = Server.HtmlEncode(d.DiaChiGiao);
            ltSoMatHang.Text = d.SoMatHang + " mặt hàng, tổng "
                               + d.TongSoLuong + " sản phẩm";
            ltTongTien.Text = HienThi.Tien(d.TongTien);

            if (!string.IsNullOrEmpty(d.LyDoHuy))
            {
                ltLyDoHuy.Text = Server.HtmlEncode(d.LyDoHuy);
                pnlLyDoHuy.Visible = true;
            }

            rptChiTiet.DataSource = DonHangBLL.GetChiTiet(d.MaDonHang);
            rptChiTiet.DataBind();

            rptLichSu.DataSource = DonHangBLL.GetLichSu(d.MaDonHang);
            rptLichSu.DataBind();
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
