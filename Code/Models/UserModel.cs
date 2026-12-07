using System;

namespace WebApp.Models
{
    /// <summary>Tai khoan - ba vai tro Admin, NhanVien, KhachHang.</summary>
    public class UserModel
    {
        public int UserID { get; set; }
        public string Username { get; set; }
        public string PasswordHash { get; set; }
        public string PasswordSalt { get; set; }
        public string FullName { get; set; }
        public string Email { get; set; }
        /// <summary>Dung de dien san khi khach dat hang.</summary>
        public string DienThoai { get; set; }
        /// <summary>Dia chi giao hang mac dinh cua khach.</summary>
        public string DiaChi { get; set; }
        public string Role { get; set; }
        public bool IsActive { get; set; }
        public DateTime CreatedAt { get; set; }

        /* Do stored procedure tinh, khong co cot tuong ung trong bang */
        public int SoDon { get; set; }
    }
}
