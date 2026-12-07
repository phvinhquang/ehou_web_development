using System;
using System.Data;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Quan ly tai khoan. CHI Admin - day la trang nang quyen, NhanVien vao
    /// duoc thi tu nang minh len Admin duoc.
    /// </summary>
    public partial class QLNguoiDung : BasePage
    {
        private string SapTheo
        {
            get { return (string)(ViewState["Sap"] ?? "UserID"); }
            set { ViewState["Sap"] = value; }
        }

        private bool SapGiam
        {
            get { return ViewState["Giam"] != null && (bool)ViewState["Giam"]; }
            set { ViewState["Giam"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;

            if (!IsPostBack) LoadData();
        }

        private void LoadData()
        {
            try
            {
                DataTable dt = UserBLL.GetAll();

                /* Bang tai khoan nho nen sap xep trong bo nho la du. Danh sach
                   san pham va don hang thi sap o phia CSDL vi co the rat dai. */
                gvUser.DataSource = GridHelper.SapXep(dt, SapTheo, SapGiam);
                gvUser.DataBind();
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không tải được danh sách tài khoản.", false);
            }
        }

        protected void gvUser_Sorting(object sender, GridViewSortEventArgs e)
        {
            string cot = SapTheo;
            bool giam = SapGiam;

            GridHelper.DoiChieu(e, ref cot, ref giam);

            SapTheo = cot;
            SapGiam = giam;
            LoadData();
        }

        protected void gvUser_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out id)) return;

            switch (e.CommandName)
            {
                case "LenNhanVien":
                    DoiVaiTro(id, AuthGuard.RoleNhanVien,
                              "Đã nâng tài khoản lên Nhân viên.");
                    break;

                case "XuongKhachHang":
                    DoiVaiTro(id, AuthGuard.RoleKhachHang,
                              "Đã chuyển tài khoản về Khách hàng.");
                    break;

                case "DoiTrangThai":
                    DoiTrangThai(id);
                    break;
            }
        }

        private void DoiVaiTro(int userId, string role, string thongBaoOk)
        {
            string error;
            bool ok = UserBLL.SetRole(userId, role, AuthGuard.CurrentUserId,
                                      out error);
            LoadData();
            ShowMessage(ok ? thongBaoOk : error, ok);
        }

        private void DoiTrangThai(int userId)
        {
            UserModel u = UserBLL.GetById(userId);
            if (u == null)
            {
                ShowMessage("Không tìm thấy tài khoản.", false);
                return;
            }

            string error;
            bool ok = UserBLL.SetActive(userId, !u.IsActive,
                                        AuthGuard.CurrentUserId, out error);
            LoadData();

            ShowMessage(ok
                ? (u.IsActive ? "Đã khóa tài khoản." : "Đã mở khóa tài khoản.")
                : error, ok);
        }

        protected bool LaKhachHang(object role)
        {
            return Convert.ToString(role) == AuthGuard.RoleKhachHang;
        }

        protected bool LaNhanVien(object role)
        {
            return Convert.ToString(role) == AuthGuard.RoleNhanVien;
        }

        protected string TenVaiTro(object role)
        {
            string r = Convert.ToString(role);

            if (r == AuthGuard.RoleAdmin)
                return "<span class=\"nhan nhan-giao\">Quản trị viên</span>";
            if (r == AuthGuard.RoleNhanVien)
                return "<span class=\"nhan nhan-xacnhan\">Nhân viên</span>";

            return "<span class=\"nhan nhan-an\">Khách hàng</span>";
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
