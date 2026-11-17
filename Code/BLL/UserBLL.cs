using System;
using System.Data;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>Xac thuc va quan ly tai khoan.</summary>
    public static class UserBLL
    {
        public static UserModel Login(string username, string password,
                                      out string error)
        {
            error = string.Empty;

            if (string.IsNullOrWhiteSpace(username)
                || string.IsNullOrWhiteSpace(password))
            {
                error = "Vui lòng nhập đầy đủ tài khoản và mật khẩu.";
                return null;
            }

            UserModel user = UserDAL.GetByUsername(username.Trim());

            /* Bao loi CHUNG CHUNG - khong tiet lo tai khoan co ton tai hay
               khong. Tach hai cau "sai tài khoản" va "sai mật khẩu" la giup
               ke thu mat khau biet tai khoan nao co that tren he thong. */
            if (user == null)
            {
                error = "Tài khoản hoặc mật khẩu không đúng.";
                return null;
            }

            if (!user.IsActive)
            {
                error = "Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên.";
                return null;
            }

            if (!SecurityHelper.VerifyPassword(password, user.PasswordSalt,
                                               user.PasswordHash))
            {
                error = "Tài khoản hoặc mật khẩu không đúng.";
                return null;
            }

            return user;
        }

        /// <summary>Dang ky tai khoan khach hang. Tra ve UserID vua tao, 0 neu that bai.</summary>
        public static int DangKyKhachHang(string username, string password,
                                          string fullName, string email,
                                          string dienThoai, string diaChi,
                                          out string error)
        {
            error = string.Empty;

            if (!ValidationHelper.IsValidUsername(username))
            {
                error = "Tài khoản phải từ 3-50 ký tự, chỉ gồm chữ, số và dấu gạch dưới.";
                return 0;
            }

            if (!ValidationHelper.IsStrongPassword(password))
            {
                error = "Mật khẩu tối thiểu 6 ký tự, phải có cả chữ và số.";
                return 0;
            }

            if (!ValidationHelper.IsValidEmail(email))
            {
                error = "Email không hợp lệ.";
                return 0;
            }

            if (!string.IsNullOrWhiteSpace(dienThoai)
                && !ValidationHelper.IsValidPhone(dienThoai))
            {
                error = "Số điện thoại không hợp lệ.";
                return 0;
            }

            if (UserDAL.ExistsUsername(username.Trim()))
            {
                error = "Tài khoản đã tồn tại. Vui lòng chọn tên khác.";
                return 0;
            }

            string salt = SecurityHelper.GenerateSalt();

            UserModel m = new UserModel
            {
                Username = username.Trim(),
                PasswordSalt = salt,
                PasswordHash = SecurityHelper.HashPassword(password, salt),
                FullName = ValidationHelper.Trim(fullName),
                Email = ValidationHelper.Trim(email),
                DienThoai = ValidationHelper.Trim(dienThoai),
                DiaChi = ValidationHelper.Trim(diaChi),

                /* Vai tro GAN CUNG o day, khong doc tu bieu mau. De giao dien
                   quyet dinh vai tro thi chi can sua mot o an tren trang dang
                   ky la tu phong minh lam quan tri vien. */
                Role = AuthGuard.RoleKhachHang
            };

            return UserDAL.Insert(m);
        }

        public static UserModel GetByUsername(string username)
        {
            return string.IsNullOrWhiteSpace(username)
                   ? null : UserDAL.GetByUsername(username.Trim());
        }

        public static UserModel GetById(int id)
        {
            return id <= 0 ? null : UserDAL.GetById(id);
        }

        public static DataTable GetAll()
        {
            return UserDAL.GetAll();
        }

        /// <summary>Cap nhat thong tin lien he cua chinh nguoi dang dang nhap.</summary>
        public static bool CapNhatThongTin(UserModel m, out string error)
        {
            error = string.Empty;

            if (m == null || m.UserID <= 0)
            {
                error = "Không xác định được tài khoản.";
                return false;
            }

            if (!string.IsNullOrWhiteSpace(m.Email)
                && !ValidationHelper.IsValidEmail(m.Email))
            {
                error = "Email không hợp lệ.";
                return false;
            }

            if (!string.IsNullOrWhiteSpace(m.DienThoai)
                && !ValidationHelper.IsValidPhone(m.DienThoai))
            {
                error = "Số điện thoại không hợp lệ.";
                return false;
            }

            m.FullName = ValidationHelper.Trim(m.FullName);
            m.Email = ValidationHelper.Trim(m.Email);
            m.DienThoai = ValidationHelper.Trim(m.DienThoai);
            m.DiaChi = ValidationHelper.Trim(m.DiaChi);

            return UserDAL.Update(m) > 0;
        }

        public static bool SetRole(int userId, string role,
                                   int userDangDangNhap, out string error)
        {
            error = string.Empty;

            if (userId <= 0)
            {
                error = "Không xác định được tài khoản.";
                return false;
            }

            if (userId == userDangDangNhap)
            {
                error = "Không thể tự đổi vai trò của chính mình.";
                return false;
            }

            if (role != AuthGuard.RoleAdmin && role != AuthGuard.RoleNhanVien
                && role != AuthGuard.RoleKhachHang)
            {
                error = "Vai trò không hợp lệ.";
                return false;
            }

            return UserDAL.SetRole(userId, role) > 0;
        }

        public static bool SetActive(int userId, bool isActive,
                                     int userDangDangNhap, out string error)
        {
            error = string.Empty;

            if (userId <= 0)
            {
                error = "Không xác định được tài khoản.";
                return false;
            }

            /* Khong cho tu khoa chinh minh: chi can mot cai bam nham la khong
               ai con vao duoc khu quan tri nua. */
            if (userId == userDangDangNhap && !isActive)
            {
                error = "Không thể tự khóa tài khoản của chính mình.";
                return false;
            }

            return UserDAL.SetActive(userId, isActive) > 0;
        }
    }
}
