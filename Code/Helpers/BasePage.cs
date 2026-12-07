using System;
using System.Web.UI;
using WebApp.BLL;
using WebApp.Models;

namespace WebApp.Helpers
{
    /// <summary>
    /// Lop trang co so cho MOI trang .aspx trong he thong.
    ///
    /// Nhiem vu: gan ViewStateUserKey de chong CSRF.
    ///
    /// VI SAO PHAI DAT O DAY MA KHONG DAT TRONG MASTERPAGE:
    /// ViewStateUserKey la thuoc tinh cua System.Web.UI.Page, KHONG co
    /// trong System.Web.UI.MasterPage. Dat trong code-behind cua master
    /// page se khong bien dich duoc.
    ///
    /// Va phai gan trong OnInit chu khong phai OnLoad, vi ViewState duoc
    /// sinh sau giai doan Init - gan o Load thi khong con tac dung.
    ///
    /// Cach dung: moi trang khai bao ke thua BasePage thay vi Page.
    ///     public partial class Login : BasePage
    /// </summary>
    public class BasePage : Page
    {
        /// <summary>
        /// Dung the img cho anh dai dien cua bai, goi tu markup.
        ///
        /// Dat o day de moi trang ke thua BasePage goi duoc bang mot ten
        /// ngan trong bieu thuc &lt;%# %&gt;, khoi phai nhap namespace
        /// WebApp.Helpers vao tung tep .aspx.
        /// </summary>
        protected string TheAnh(object anh, object moTa, bool uuTien = false)
        {
            return AnhHelper.The(anh, moTa, uuTien);
        }

        /// <summary>
        /// Chan moi su kien postback khi AuthGuard da chuyen huong yeu cau nay.
        ///
        /// Page_Load goi RequireLogin/RequireRole va return khi bi tu choi,
        /// nhung ASP.NET van chay tiep RaisePostBackEvent sau Page_Load - nghia
        /// la handler cua nut (xoa, duyet, xuat CSV, doi vai tro...) van chay
        /// voi mot POST nguoi dung chua dang nhap / khong du quyen gui toi.
        /// Chan tap trung o day de moi trang ke thua BasePage deu duoc bao ve,
        /// khong phai nho them kiem tra vao tung handler.
        /// </summary>
        protected override void RaisePostBackEvent(IPostBackEventHandler sourceControl,
                                                   string eventArgument)
        {
            if (AuthGuard.DaChuyenHuong) return;

            base.RaisePostBackEvent(sourceControl, eventArgument);
        }

        protected override void OnInit(EventArgs e)
        {
            KhoiPhucPhienTuVe();

            if (AuthGuard.IsLoggedIn)
            {
                ViewStateUserKey = Session.SessionID;
            }

            base.OnInit(e);
        }

        /// <summary>
        /// Dung lai Session tu ve xac thuc khi nguoi dung da tick "Ghi nho
        /// dang nhap" va quay lai sau khi Session het han.
        ///
        /// Dat o day chu khong dat trong AuthGuard: BasePage la lop co so cua
        /// tang giao dien nen goi xuong BLL la binh thuong, con AuthGuard la
        /// lop tien ich dung chung, khong nen phu thuoc vao tang nghiep vu.
        ///
        /// Vai tro va co kich hoat hay khong deu doc lai TU CSDL. Ve chi noi
        /// "day la ai", khong noi "nguoi nay duoc lam gi".
        /// </summary>
        private static void KhoiPhucPhienTuVe()
        {
            if (AuthGuard.IsLoggedIn) return;

            string username = AuthGuard.TenTrongVe;
            if (string.IsNullOrEmpty(username)) return;

            try
            {
                UserModel u = UserBLL.GetByUsername(username);

                if (u == null || !u.IsActive)
                {
                    // Tai khoan da bi xoa hoac bi khoa sau khi phat ve.
                    AuthGuard.SignOut();
                    return;
                }

                AuthGuard.SignIn(u.UserID, u.Username, u.FullName, u.Role);
            }
            catch (Exception ex)
            {
                // Khong dung duoc phien thi coi nhu chua dang nhap, khong lam
                // vo trang. Trang can quyen se tu chuyen ve man hinh dang nhap.
                WebApp.Helpers.LogHelper.Loi(ex);
            }
        }
    }
}
