using System;
using System.Collections.Generic;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    public partial class ChiTietTin : BasePage
    {
        private int MaTin
        {
            get { return ViewState["MaTin"] == null ? 0 : (int)ViewState["MaTin"]; }
            set { ViewState["MaTin"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (!NapBai()) return;
                TinBLL.TangLuotXem(MaTin);
            }
        }

        private bool NapBai()
        {
            string tham = Request.QueryString["tin"];

            if (string.IsNullOrWhiteSpace(tham))
            {
                KhongThay();
                return false;
            }

            try
            {
                TinModel m;
                int ma;

                /* Ca hai duong deu CHI tra ve tin DA DANG. Khach sua so tren
                   duong dan cung khong doc duoc ban nhap - day la cho thuc
                   hien dieu do. */
                if (int.TryParse(tham, out ma) && ma > 0)
                {
                    m = TinBLL.GetById(ma);
                    if (m != null && m.TrangThai != TinBLL.TT_DA_DANG) m = null;
                }
                else
                {
                    m = TinBLL.GetByDuongDan(tham);
                }

                if (m == null)
                {
                    KhongThay();
                    return false;
                }

                MaTin = m.MaTin;
                HienBai(m);
                NapTinKhac(m);
                return true;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                pnlTin.Visible = false;
                ShowLoi("Không tải được bài viết. Vui lòng thử lại sau.");
                return false;
            }
        }

        private void KhongThay()
        {
            pnlTin.Visible = false;
            ltPageTitle.Text = "Không tìm thấy bài viết";
            ShowLoi("Không tìm thấy bài viết, hoặc bài viết chưa được đăng.");
        }

        private void HienBai(TinModel m)
        {
            ltPageTitle.Text = Server.HtmlEncode(m.TieuDe) + " – Tân Phát";
            ltChuyenMuc.Text = Server.HtmlEncode(m.TenChuyenMuc);
            ltTieuDe.Text = Server.HtmlEncode(m.TieuDe);
            ltTomTat.Text = Server.HtmlEncode(m.TomTat);
            ltTacGia.Text = Server.HtmlEncode(m.TenTacGia);
            ltLuotXem.Text = (m.LuotXem + 1).ToString("N0");

            ltNgay.Text = m.NgayDang.HasValue
                          ? m.NgayDang.Value.ToString("dd/MM/yyyy HH:mm")
                          : m.NgayTao.ToString("dd/MM/yyyy HH:mm");

            ltNoiDung.Text = HtmlSanitizer.Loc(m.NoiDung);

            string anh = AnhHelper.The(m.AnhDaiDien, m.TieuDe, true);
            if (!string.IsNullOrEmpty(anh))
            {
                ltAnh.Text = anh;
                pnlAnh.Visible = true;
            }

            ltBreadcrumb.Text = " › <a href=\""
                + ResolveUrl("~/Pages/DanhSachTin.aspx?cm="
                             + Server.UrlEncode(m.DuongDanChuyenMuc))
                + "\">" + Server.HtmlEncode(m.TenChuyenMuc) + "</a>";
        }

        private void NapTinKhac(TinModel m)
        {
            try
            {
                int tong;
                List<TinModel> ds = TinBLL.GetDaDang(m.MaChuyenMuc, null,
                                                     1, 4, out tong);

                List<TinModel> khac = new List<TinModel>();
                foreach (TinModel x in ds)
                {
                    if (x.MaTin != m.MaTin) khac.Add(x);
                }
                if (khac.Count > 3) khac.RemoveRange(3, khac.Count - 3);

                if (khac.Count == 0) return;

                rptKhac.DataSource = khac;
                rptKhac.DataBind();
                pnlKhac.Visible = true;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
            }
        }

        private void ShowLoi(string message)
        {
            pnlMessage.Visible = true;
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
