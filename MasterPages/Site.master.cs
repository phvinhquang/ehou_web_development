using System;
using System.Web.UI;
using WebApp.BLL;
using WebApp.Helpers;

namespace WebApp.MasterPages
{
    /// <summary>
    /// Layout khu cong khai.
    ///
    /// Thanh dieu huong lay linh vuc va menu chan trang lay trang gioi thieu
    /// TU CSDL, khong go cung trong markup: de bai yeu cau phan gioi thieu
    /// cong ty phai quan tri duoc, nen admin them mot linh vuc moi la thanh
    /// dieu huong co ngay muc do.
    /// </summary>
    public partial class Site : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                NapDieuHuong();
            }

            /* So tren bieu tuong gio phai cap nhat o CA postback: khach vua
               bam "Thêm vào giỏ" thi con so phai doi ngay. */
            HienTaiKhoan();
        }

        private void NapDieuHuong()
        {
            try
            {
                rptLinhVuc.DataSource = LinhVucBLL.GetAll(true);
                rptLinhVuc.DataBind();

                rptTrangTinh.DataSource = TrangTinhBLL.GetMenu();
                rptTrangTinh.DataBind();
            }
            catch (Exception ex)
            {
                /* Mat dieu huong thi trang van doc duoc. Khong de ngoai le o
                   day lam vo ca trang. */
                WebApp.Helpers.LogHelper.Loi(ex);
            }
        }

        private void HienGioHang()
        {
            // Badge hien tong so luong, ke ca khi them vao san pham da co.
            ltSoGio.Text = GioHangBLL.TongSoLuong.ToString();
        }

        protected override void OnPreRender(EventArgs e)
        {
            HienGioHang();
            base.OnPreRender(e);
        }

        private void HienTaiKhoan()
        {
            bool daVao = AuthGuard.IsLoggedIn;

            phChuaDangNhap.Visible = !daVao;
            phDaDangNhap.Visible = daVao;

            if (!daVao) return;

            string ten = string.IsNullOrEmpty(AuthGuard.CurrentFullName)
                         ? AuthGuard.CurrentUserName
                         : AuthGuard.CurrentFullName;

            ltXinChao.Text = Server.HtmlEncode(ten);

            /* Chi Admin va NhanVien thay duong vao khu quan tri. Day chi la
               tien loi cho nguoi dung; viec chan quyen that su do AuthGuard
               lam trong tung trang quan tri. */
            lnkQuanTri.Visible = AuthGuard.IsQuanLy;
        }

        protected void btnTimKiem_Click(object sender, EventArgs e)
        {
            string q = ValidationHelper.Trim(txtTimKiem.Text);

            Response.Redirect("~/Pages/DanhSachSanPham.aspx?q="
                              + Server.UrlEncode(q), false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
