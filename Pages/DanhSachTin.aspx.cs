using System;
using System.Collections.Generic;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Danh sach tin tuc cong ty. Mang thu tu trong bon mang de bai yeu cau.
    /// </summary>
    public partial class DanhSachTin : BasePage
    {
        private int Trang
        {
            get { return ViewState["Trang"] == null ? 1 : (int)ViewState["Trang"]; }
            set { ViewState["Trang"] = value; }
        }

        private int? MaChuyenMuc
        {
            get { return (int?)ViewState["MaCM"]; }
            set { ViewState["MaCM"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                NapChuyenMuc();
                DocThamSo();
                LoadData();
            }
        }

        private void NapChuyenMuc()
        {
            try
            {
                rptChuyenMuc.DataSource = TinBLL.GetChuyenMuc(true);
                rptChuyenMuc.DataBind();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
            }
        }

        private void DocThamSo()
        {
            ltTieuDe.Text = "Tin tức";
            ltPageTitle.Text = "Tin tức – Tân Phát";
            ltBreadcrumb.Text = " › Tin tức";

            string cm = Request.QueryString["cm"];
            if (string.IsNullOrWhiteSpace(cm)) return;

            ChuyenMucTinModel m = TinBLL.GetChuyenMucByDuongDan(cm);
            if (m == null)
            {
                ShowLoi("Không tìm thấy chuyên mục.");
                return;
            }

            MaChuyenMuc = m.MaChuyenMuc;
            ltTieuDe.Text = Server.HtmlEncode(m.TenChuyenMuc);
            ltPageTitle.Text = m.TenChuyenMuc + " – Tân Phát";
            ltBreadcrumb.Text = " › <a href=\""
                + ResolveUrl("~/Pages/DanhSachTin.aspx") + "\">Tin tức</a> › "
                + Server.HtmlEncode(m.TenChuyenMuc);
        }

        private void LoadData()
        {
            try
            {
                int tong;
                List<TinModel> ds = TinBLL.GetDaDang(
                    MaChuyenMuc, null, Trang, TinBLL.CO_TRANG_MAC_DINH, out tong);

                rptTin.DataSource = ds;
                rptTin.DataBind();

                pnlTrong.Visible = ds.Count == 0;
                ltDem.Text = tong == 0 ? string.Empty : tong + " bài viết";

                int soTrang = (tong + TinBLL.CO_TRANG_MAC_DINH - 1)
                              / TinBLL.CO_TRANG_MAC_DINH;
                if (soTrang < 1) soTrang = 1;

                pnlPager.Visible = soTrang > 1;
                ltTrang.Text = "Trang " + Trang + " / " + soTrang;
                lbPrev.Enabled = Trang > 1;
                lbNext.Enabled = Trang < soTrang;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowLoi("Không tải được danh sách tin.");
            }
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

        private void ShowLoi(string message)
        {
            pnlMessage.Visible = true;
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
