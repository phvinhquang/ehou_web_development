using System;
using WebApp.BLL;
using WebApp.Helpers;

namespace WebApp
{
    /// <summary>
    /// Trang chu: gioi thieu linh vuc hoat dong, san pham noi bat va tin moi
    /// - dung ba trong bon mang ma de bai yeu cau, mang thu tu la ban hang
    /// nam o cac trang san pham va gio hang.
    /// </summary>
    public partial class _Default : BasePage
    {
        private const int SO_SAN_PHAM = 8;
        private const int SO_TIN = 3;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) NapTrangChu();
        }

        private void NapTrangChu()
        {
            try
            {
                /* Linh vuc: chi lay muc DANG KICH HOAT. Admin tat mot linh
                   vuc la no bien khoi trang chu ngay, khong phai sua markup. */
                rptLinhVuc.DataSource = LinhVucBLL.GetAll(true);
                rptLinhVuc.DataBind();

                /* San pham noi bat. GetNoiBat chi tra ve san pham DANG BAN -
                   dieu kien nam trong stored procedure, nen trang chu khong
                   co duong nao hien san pham dang an. */
                rptSanPham.DataSource = SanPhamBLL.GetNoiBat(SO_SAN_PHAM);
                rptSanPham.DataBind();

                /* Tin: chi tin DA DANG */
                rptTin.DataSource = TinBLL.GetNoiBat(SO_TIN);
                rptTin.DataBind();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                HienLoi("Không tải được dữ liệu trang chủ. Vui lòng thử lại sau.");
            }
        }

        private void HienLoi(string message)
        {
            pnlMessage.Visible = true;
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
