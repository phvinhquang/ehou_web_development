using System;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Trang gioi thieu tinh - noi dung lay tu CSDL theo duong dan chu.
    ///
    /// De bai yeu cau trang gioi thieu cong ty phai quan tri duoc. Neu go
    /// cung noi dung vao tep .aspx thi moi lan cong ty sua mot con so la phai
    /// bien dich lai va trien khai lai ca du an.
    /// </summary>
    public partial class TrangTinh : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) NapTrang();
        }

        private void NapTrang()
        {
            string tham = Request.QueryString["trang"];

            if (string.IsNullOrWhiteSpace(tham))
            {
                KhongThay();
                return;
            }

            try
            {
                /* GetByDuongDan CHI tra ve trang dang kich hoat, nen mot trang
                   da tat khong doc duoc tu phia cong khai du biet duong dan. */
                TrangTinhModel m = TrangTinhBLL.GetByDuongDan(tham);

                if (m == null)
                {
                    KhongThay();
                    return;
                }

                ltPageTitle.Text = Server.HtmlEncode(m.TieuDe) + " – Tân Phát";
                ltTieuDe.Text = Server.HtmlEncode(m.TieuDe);
                ltBreadcrumb.Text = " › " + Server.HtmlEncode(m.TieuDe);
                ltNgay.Text = m.NgayCapNhat.ToString("dd/MM/yyyy");

                /* Loc lai lan nua khi doc: du lieu trong CSDL da duoc loc luc
                   ghi, nhung loc lai thi mot ban ghi cu tu truoc khi co bo loc
                   cung khong gay hai. */
                ltNoiDung.Text = HtmlSanitizer.Loc(m.NoiDung);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                pnlTrang.Visible = false;
                ShowLoi("Không tải được nội dung trang. Vui lòng thử lại sau.");
            }
        }

        private void KhongThay()
        {
            pnlTrang.Visible = false;
            ltPageTitle.Text = "Không tìm thấy trang";
            ShowLoi("Không tìm thấy trang này.");
        }

        private void ShowLoi(string message)
        {
            pnlMessage.Visible = true;
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
