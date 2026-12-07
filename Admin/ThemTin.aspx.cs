using System;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Viet va sua tin tuc cong ty. CHI Admin.
    ///
    /// Trang duoc tat Request Validation trong Web.config vi o noi dung nhan
    /// HTML. Noi dung BAT BUOC di qua HtmlSanitizer.Loc() trong
    /// TinBLL.ChuanBi() truoc khi xuong CSDL.
    /// </summary>
    public partial class ThemTin : BasePage
    {
        private int MaTin
        {
            get { return ViewState["Ma"] == null ? 0 : (int)ViewState["Ma"]; }
            set { ViewState["Ma"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;

            if (IsPostBack) return;

            NapChuyenMuc();

            int ma;
            if (int.TryParse(Request.QueryString["ma"], out ma) && ma > 0)
            {
                MaTin = ma;
                NapBai(ma);
            }
            else
            {
                ltPageTitle.Text = "Viết bài mới";
                ltTieuDe.Text = "Viết bài mới";
            }
        }

        private void NapChuyenMuc()
        {
            ddlChuyenMuc.Items.Clear();
            foreach (ChuyenMucTinModel c in TinBLL.GetChuyenMuc(false))
            {
                ddlChuyenMuc.Items.Add(new ListItem(c.TenChuyenMuc,
                                                    c.MaChuyenMuc.ToString()));
            }
        }

        private void NapBai(int ma)
        {
            TinModel m = TinBLL.GetById(ma);
            if (m == null)
            {
                pnlForm.Visible = false;
                ShowMessage("Không tìm thấy bài viết.", false);
                return;
            }

            ltPageTitle.Text = "Sửa bài viết";
            ltTieuDe.Text = "Sửa bài viết";

            txtTieuDe.Text = m.TieuDe;
            txtDuongDan.Text = m.DuongDan;
            txtTomTat.Text = m.TomTat;
            txtNoiDung.Text = m.NoiDung;
            txtAnh.Text = m.AnhDaiDien;
            chkNoiBat.Checked = m.NoiBat;

            ChonTrongDanhSach(ddlChuyenMuc, m.MaChuyenMuc);
            ChonTrongDanhSach(ddlTrangThai, m.TrangThai);
        }

        private static void ChonTrongDanhSach(DropDownList ddl, int giaTri)
        {
            ListItem it = ddl.Items.FindByValue(giaTri.ToString());
            if (it != null)
            {
                ddl.ClearSelection();
                it.Selected = true;
            }
        }

        protected void btnLuu_Click(object sender, EventArgs e)
        {
            Page.Validate("vgTin");
            if (!Page.IsValid) return;

            try
            {
                int maCM;
                int.TryParse(ddlChuyenMuc.SelectedValue, out maCM);

                byte trangThai;
                byte.TryParse(ddlTrangThai.SelectedValue, out trangThai);

                TinModel m = new TinModel
                {
                    MaTin = MaTin,
                    MaChuyenMuc = maCM,
                    TieuDe = txtTieuDe.Text,
                    DuongDan = txtDuongDan.Text,
                    TomTat = txtTomTat.Text,
                    NoiDung = txtNoiDung.Text,
                    AnhDaiDien = txtAnh.Text,
                    NoiBat = chkNoiBat.Checked,
                    TrangThai = trangThai,

                    /* Luon truyen nguoi dang dang nhap lam tac gia. Voi ban ghi
                       da co, sp_Tin_Update khong dung tham so nay - tac gia cua
                       bai khong doi khi sua noi dung - nhung TinBLL.Validate
                       van doi TacGia > 0, nen phai truyen. */
                    TacGia = AuthGuard.CurrentUserId
                };

                string error;

                if (MaTin > 0)
                {
                    if (!TinBLL.Update(m, out error))
                    {
                        ShowMessage(error, false);
                        return;
                    }
                    ShowMessage("Đã cập nhật bài viết.", true);
                }
                else
                {
                    int ma = TinBLL.Insert(m, out error);
                    if (ma <= 0)
                    {
                        ShowMessage(error, false);
                        return;
                    }
                    MaTin = ma;
                    ltTieuDe.Text = "Sửa bài viết";
                    ShowMessage("Đã lưu bài viết.", true);
                }
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không lưu được bài viết. Vui lòng thử lại.", false);
            }
        }

        protected void btnBoQua_Click(object sender, EventArgs e)
        {
            Response.Redirect("~/Admin/ThemTin.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
