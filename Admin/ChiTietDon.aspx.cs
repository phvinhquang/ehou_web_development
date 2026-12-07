using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Chi tiet mot don hang, kem cac nut doi trang thai.
    ///
    /// Cac nut duoc sinh tu DonHangBLL.ChuyenDuocSang() chu khong go cung
    /// trong markup: danh sach do phai khop voi bang @ChoPhep trong
    /// sp_DonHang_DoiTrangThai, va go cung o hai noi thi som muon cung lech.
    /// </summary>
    public partial class ChiTietDon : BasePage
    {
        private int MaDon
        {
            get { return ViewState["MaDon"] == null ? 0 : (int)ViewState["MaDon"]; }
            set { ViewState["MaDon"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin, AuthGuard.RoleNhanVien)) return;

            if (!IsPostBack)
            {
                int ma;
                if (!int.TryParse(Request.QueryString["id"], out ma) || ma <= 0)
                {
                    KhongThay();
                    return;
                }

                MaDon = ma;
                LoadData();
            }
        }

        private void LoadData()
        {
            try
            {
                DonHangModel d = DonHangBLL.GetById(MaDon);
                if (d == null)
                {
                    KhongThay();
                    return;
                }

                HienDon(d);
                HienNut(d);

                rptChiTiet.DataSource = DonHangBLL.GetChiTiet(MaDon);
                rptChiTiet.DataBind();

                rptLichSu.DataSource = DonHangBLL.GetLichSu(MaDon);
                rptLichSu.DataBind();
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không tải được đơn hàng.", false);
            }
        }

        private void KhongThay()
        {
            pnlDon.Visible = false;
            ShowMessage("Không tìm thấy đơn hàng.", false);
        }

        private void HienDon(DonHangModel d)
        {
            ltMaDon.Text = Server.HtmlEncode(d.MaDonHienThi);
            ltTrangThai.Text = HienThi.NhanTrangThaiDon(d.TrangThai);
            ltNgayDat.Text = d.NgayDat.ToString("dd/MM/yyyy HH:mm");
            ltHoTen.Text = Server.HtmlEncode(d.HoTen);
            ltDienThoai.Text = Server.HtmlEncode(d.DienThoai);
            ltEmail.Text = string.IsNullOrEmpty(d.Email)
                           ? "—" : Server.HtmlEncode(d.Email);
            ltDiaChi.Text = Server.HtmlEncode(d.DiaChiGiao);
            ltGhiChu.Text = string.IsNullOrEmpty(d.GhiChu)
                            ? "—" : Server.HtmlEncode(d.GhiChu);

            ltKhachHang.Text = d.MaKhachHang.HasValue
                               ? "Tài khoản #" + d.MaKhachHang.Value
                               : "Khách không đăng nhập";

            ltNguoiXuLy.Text = string.IsNullOrEmpty(d.TenNguoiXuLy)
                               ? "—" : Server.HtmlEncode(d.TenNguoiXuLy);

            ltTongTien.Text = HienThi.Tien(d.TongTien);
            ltTienTinhLai.Text = HienThi.Tien(d.TienTinhLai);

            if (!string.IsNullOrEmpty(d.LyDoHuy))
            {
                ltLyDoHuy.Text = Server.HtmlEncode(d.LyDoHuy);
                pnlLyDoHuy.Visible = true;
            }
        }

        /// <summary>
        /// Sinh nut cho tung buoc chuyen hop le tu trang thai hien tai.
        /// </summary>
        private void HienNut(DonHangModel d)
        {
            byte[] duoc = DonHangBLL.ChuyenDuocSang(d.TrangThai);

            pnlThaoTac.Visible = duoc.Length > 0;
            pnlKetThuc.Visible = duoc.Length == 0;

            if (duoc.Length == 0) return;

            List<object> nut = new List<object>();
            bool coHuy = false;

            foreach (byte tt in duoc)
            {
                bool huy = tt == DonHangBLL.TT_DA_HUY;
                if (huy) coHuy = true;

                nut.Add(new
                {
                    TrangThai = tt,
                    Nhan = huy ? "Hủy đơn"
                               : "Chuyển sang: " + DonHangBLL.TenTrangThai(tt),
                    Lop = huy ? "tp-btn tp-btn-danger" : "tp-btn tp-btn-primary",
                    Hoi = "return confirm('"
                          + (huy ? "Hủy đơn hàng này? Tồn kho sẽ được trả lại."
                                 : "Chuyển đơn sang trạng thái "
                                   + DonHangBLL.TenTrangThai(tt) + "?")
                          + "');"
                });
            }

            rptNut.DataSource = nut;
            rptNut.DataBind();

            /* O nhap ly do chi hien khi don co the bi huy - do la truong hop
               duy nhat can ly do. */
            pnlLyDo.Visible = coHuy;
        }

        protected void rptNut_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "Doi") return;

            byte tt;
            if (!byte.TryParse(Convert.ToString(e.CommandArgument), out tt)) return;

            string error;
            bool ok = DonHangBLL.DoiTrangThai(
                MaDon, tt, AuthGuard.CurrentUserId, AuthGuard.CurrentRole,
                txtLyDo.Text, out error);

            LoadData();

            if (ok)
            {
                txtLyDo.Text = string.Empty;
                ShowMessage("Đã cập nhật trạng thái đơn hàng.", true);
            }
            else
            {
                ShowMessage(error, false);
            }
        }

        /// <summary>Ten nguoi thuc hien tren nhat ky, rong thi khong hien gi.</summary>
        protected string TenNguoi(object ten)
        {
            string s = ten == null ? string.Empty : ten.ToString();
            return string.IsNullOrWhiteSpace(s)
                   ? string.Empty
                   : " · " + Server.HtmlEncode(s);
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
