using System;
using System.Collections.Generic;
using WebApp.BLL;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Gioi thieu mot linh vuc hoat dong, kem cac san pham thuoc linh vuc do.
    /// Day la mang thu nhat trong bon mang de bai yeu cau.
    /// </summary>
    public partial class ChiTietLinhVuc : BasePage
    {
        private const int SO_SAN_PHAM = 4;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) NapLinhVuc();
        }

        private void NapLinhVuc()
        {
            string tham = Request.QueryString["lv"];

            if (string.IsNullOrWhiteSpace(tham))
            {
                KhongThay();
                return;
            }

            try
            {
                /* GetByDuongDan CHI tra ve linh vuc dang kich hoat. */
                LinhVucModel m = LinhVucBLL.GetByDuongDan(tham);

                if (m == null)
                {
                    KhongThay();
                    return;
                }

                ltPageTitle.Text = Server.HtmlEncode(m.TenLinhVuc) + " – Tân Phát";
                ltTen.Text = Server.HtmlEncode(m.TenLinhVuc);
                ltMoTaNgan.Text = Server.HtmlEncode(m.MoTaNgan);
                ltBreadcrumb.Text = " › " + Server.HtmlEncode(m.TenLinhVuc);

                ltNoiDung.Text = HtmlSanitizer.Loc(m.NoiDung);

                NapSanPham(m.MaLinhVuc);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                pnlLinhVuc.Visible = false;
                ShowLoi("Không tải được nội dung. Vui lòng thử lại sau.");
            }
        }

        /// <summary>
        /// San pham thuoc linh vuc nay.
        ///
        /// sp_SanPham_GetDangBan loc theo LOAI chu khong theo linh vuc, nen o
        /// day loc them trong bo nho tren mot trang ket qua. Chap nhan duoc vi
        /// day chi la khoi gioi thieu bon san pham o cuoi trang, khong phai
        /// danh sach day du - danh sach day du nam o trang san pham.
        /// </summary>
        private void NapSanPham(int maLinhVuc)
        {
            try
            {
                int tong;
                List<SanPhamModel> ds = SanPhamDAL.GetDangBan(
                    null, null, null, null, null, "Moi", 1, 60, out tong);

                List<SanPhamModel> thuoc = new List<SanPhamModel>();
                foreach (SanPhamModel x in ds)
                {
                    if (x.MaLinhVuc.HasValue && x.MaLinhVuc.Value == maLinhVuc)
                    {
                        thuoc.Add(x);
                        if (thuoc.Count == SO_SAN_PHAM) break;
                    }
                }

                if (thuoc.Count == 0) return;

                rptSanPham.DataSource = thuoc;
                rptSanPham.DataBind();
                pnlSanPham.Visible = true;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
            }
        }

        private void KhongThay()
        {
            pnlLinhVuc.Visible = false;
            ltPageTitle.Text = "Không tìm thấy lĩnh vực";
            ShowLoi("Không tìm thấy lĩnh vực hoạt động này.");
        }

        private void ShowLoi(string message)
        {
            pnlMessage.Visible = true;
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
