using System;
using System.Collections.Generic;
using System.Data;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Tang truy cap du lieu: CHI goi stored procedure va do du lieu vao Model.
    /// KHONG chua quy tac nghiep vu. KHONG cham vao control giao dien.
    /// </summary>
    public static class UserDAL
    {
        public static UserModel GetByUsername(string username)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_User_GetByUsername", CommandType.StoredProcedure,
                DBConnection.Param("@Username", username));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static UserModel GetById(int userId)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_User_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@UserID", userId));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static DataTable GetAll()
        {
            return DBConnection.ExecuteDataTable("sp_User_GetAll",
                                                 CommandType.StoredProcedure);
        }

        public static int Insert(UserModel m)
        {
            object id = DBConnection.ExecuteScalar(
                "sp_User_Insert", CommandType.StoredProcedure,
                DBConnection.Param("@Username", m.Username),
                DBConnection.Param("@PasswordHash", m.PasswordHash),
                DBConnection.Param("@PasswordSalt", m.PasswordSalt),
                DBConnection.Param("@FullName", m.FullName),
                DBConnection.Param("@Email", m.Email),
                DBConnection.Param("@DienThoai", m.DienThoai),
                DBConnection.Param("@DiaChi", m.DiaChi),
                DBConnection.Param("@Role", m.Role));

            return id == null || id == DBNull.Value ? 0 : Convert.ToInt32(id);
        }

        /// <summary>
        /// Cap nhat thong tin lien he. KHONG doi Username, Role hay mat khau -
        /// ba thu do co duong rieng de tranh mot man hinh sua duoc tat ca.
        /// </summary>
        public static int Update(UserModel m)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_User_Update", CommandType.StoredProcedure,
                DBConnection.Param("@UserID", m.UserID),
                DBConnection.Param("@FullName", m.FullName),
                DBConnection.Param("@Email", m.Email),
                DBConnection.Param("@DienThoai", m.DienThoai),
                DBConnection.Param("@DiaChi", m.DiaChi));

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }

        public static bool ExistsUsername(string username)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_User_ExistsUsername", CommandType.StoredProcedure,
                DBConnection.Param("@Username", username));

            return n != null && n != DBNull.Value && Convert.ToInt32(n) > 0;
        }

        public static int SetRole(int userId, string role)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_User_SetRole", CommandType.StoredProcedure,
                DBConnection.Param("@UserID", userId),
                DBConnection.Param("@Role", role));

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }

        public static int SetActive(int userId, bool isActive)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_User_SetActive", CommandType.StoredProcedure,
                DBConnection.Param("@UserID", userId),
                DBConnection.Param("@IsActive", isActive));

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }

        private static UserModel Map(DataRow r)
        {
            return new UserModel
            {
                UserID = Convert.ToInt32(r["UserID"]),
                Username = r["Username"].ToString(),
                PasswordHash = r.Table.Columns.Contains("PasswordHash")
                               && r["PasswordHash"] != DBNull.Value
                               ? r["PasswordHash"].ToString() : string.Empty,
                PasswordSalt = r.Table.Columns.Contains("PasswordSalt")
                               && r["PasswordSalt"] != DBNull.Value
                               ? r["PasswordSalt"].ToString() : string.Empty,
                FullName = Chu(r, "FullName"),
                Email = Chu(r, "Email"),
                DienThoai = Chu(r, "DienThoai"),
                DiaChi = Chu(r, "DiaChi"),
                Role = r["Role"].ToString(),
                IsActive = Convert.ToBoolean(r["IsActive"]),
                CreatedAt = Convert.ToDateTime(r["CreatedAt"])
            };
        }

        private static string Chu(DataRow r, string cot)
        {
            if (!r.Table.Columns.Contains(cot)) return string.Empty;
            return r[cot] == DBNull.Value ? string.Empty : r[cot].ToString();
        }

        /// <summary>Ghi hash + salt moi. Tra ve so dong cap nhat.</summary>
        public static int DoiMatKhau(int userId, string passwordHash, string passwordSalt)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_User_DoiMatKhau", CommandType.StoredProcedure,
                DBConnection.Param("@UserID", userId),
                DBConnection.Param("@PasswordHash", passwordHash),
                DBConnection.Param("@PasswordSalt", passwordSalt));

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }
    }
}
