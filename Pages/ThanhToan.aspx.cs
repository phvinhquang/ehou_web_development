using System;
using System.Collections.Generic;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Buoc dat hang.
    ///
    /// Khach KHONG can dang nhap van dat hang duoc - de bai chi yeu cau
    /// "tiep nhan don hang", khong yeu cau phai co tai khoan. Khach da dang
    /// nhap thi don gan vao tai khoan va thong tin giao hang duoc dien san.
    /// </summary>
    public partial class ThanhToan : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (!NapGio()) return;
                DienSanThongTin();
            }

            pnlChuaDangNhap.Visible = !AuthGuard.IsLoggedIn;
        }

        /// <summary>
        /// Nap gio hang. Tra ve false neu gio trong - luc do dua khach ve
        /// trang gio hang thay vi hien mot bieu mau dat hang khong co gi.
        /// </summary>
        private bool NapGio()
        {
            try
            {
                string canhBao;
                List<GioHangItemModel> ds = GioHangBLL.DocChiTiet(out canhBao);

                if (ds.Count == 0)
                {
                    Response.Redirect("~/Pages/GioHang.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return false;
                }

                if (!string.IsNullOrEmpty(canhBao)) ShowMessage(canhBao, false);

                rptGio.DataSource = ds;
                rptGio.DataBind();
                ltTongTien.Text = HienThi.Tien(GioHangBLL.TongTien(ds));
                return true;
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không tải được giỏ hàng. Vui lòng thử lại.", false);
                return false;
            }
        }

        /// <summary>
        /// Khach da dang nhap thi dien san ho ten, dien thoai, email va dia
        /// chi de ho khong phai go lai moi lan dat hang.
        /// </summary>
        private void DienSanThongTin()
        {
            if (!AuthGuard.IsLoggedIn) return;

            UserModel u = UserBLL.GetById(AuthGuard.CurrentUserId);
            if (u == null) return;

            txtHoTen.Text = string.IsNullOrEmpty(u.FullName) ? u.Username : u.FullName;
            txtDienThoai.Text = u.DienThoai;
            txtEmail.Text = u.Email;
            txtDiaChi.Text = u.DiaChi;
        }

        protected void btnDatHang_Click(object sender, EventArgs e)
        {
            Page.Validate("vgDat");
            if (!Page.IsValid)
            {
                NapGio();
                return;
            }

            try
            {
                string canhBao;
                List<GioHangItemModel> gio = GioHangBLL.DocChiTiet(out canhBao);

                if (gio.Count == 0)
                {
                    ShowMessage("Giỏ hàng đang trống.", false);
                    return;
                }

                DonHangModel don = new DonHangModel
                {
                    MaKhachHang = AuthGuard.IsLoggedIn
                                  ? (int?)AuthGuard.CurrentUserId : null,
                    HoTen = txtHoTen.Text,
                    DienThoai = txtDienThoai.Text,
                    Email = txtEmail.Text,
                    DiaChiGiao = txtDiaChi.Text,
                    GhiChu = txtGhiChu.Text
                };

                string maDon, error;
                int ma = DonHangBLL.DatHang(don, gio, out maDon, out error);

                if (ma <= 0)
                {
                    /* Dat hang that bai thuong la vi ton kho khong con du -
                       nap lai gio de khach thay so luong da duoc dieu chinh. */
                    NapGio();
                    ShowMessage(error, false);
                    return;
                }

                /* Dat hang xong thi XOA GIO. Khong xoa thi khach bam F5 se dat
                   thanh don thu hai. */
                GioHangBLL.XoaHet();

                pnlForm.Visible = false;
                pnlBuoc.Visible = false;
                pnlMessage.Visible = false;
                pnlXong.Visible = true;

                ltMaDon.Text = Server.HtmlEncode(maDon);
                lnkTraCuu.NavigateUrl = "~/Pages/TraCuuDon.aspx?ma="
                                        + Server.UrlEncode(maDon);
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                NapGio();
                ShowMessage("Không đặt được hàng. Vui lòng thử lại.", false);
            }
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
