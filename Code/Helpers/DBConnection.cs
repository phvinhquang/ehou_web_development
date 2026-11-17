using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace WebApp.Helpers
{
    /// <summary>
    /// Boc ADO.NET de lop DAL khong phai lap lai using/Open/Close o moi phuong thuc.
    /// Moi truy van trong du an deu di qua day.
    /// </summary>
    public static class DBConnection
    {
        private static string ConnStr
        {
            get { return ConfigurationManager.ConnectionStrings["AppDB"].ConnectionString; }
        }

        /// <summary>Tao tham so dau vao. Tu doi null thanh DBNull.</summary>
        public static SqlParameter Param(string name, object value)
        {
            return new SqlParameter(name, value ?? DBNull.Value);
        }

        /// <summary>Tao tham so dau ra (OUTPUT) cho stored procedure.</summary>
        public static SqlParameter OutputParam(string name, SqlDbType type)
        {
            return new SqlParameter(name, type) { Direction = ParameterDirection.Output };
        }

        /// <summary>
        /// Tham so dau ra co do dai - bat buoc voi kieu chuoi.
        ///
        /// Thieu do dai thi ADO.NET mac dinh coi kich thuoc bang 0 va chuoi
        /// tra ve luon rong, khong bao loi gi ca. Moi thu tuc co tham so
        /// @ThongBao deu phai dung ham nay.
        /// </summary>
        public static SqlParameter OutputParam(string name, SqlDbType type, int size)
        {
            return new SqlParameter(name, type, size)
            {
                Direction = ParameterDirection.Output
            };
        }

        /// <summary>Chay lenh khong tra ve du lieu (INSERT/UPDATE/DELETE). Tra so dong bi tac dong.</summary>
        public static int ExecuteNonQuery(string sql, CommandType type, params SqlParameter[] ps)
        {
            using (SqlConnection cnn = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand(sql, cnn))
            {
                cmd.CommandType = type;
                if (ps != null) cmd.Parameters.AddRange(ps);
                cnn.Open();
                return cmd.ExecuteNonQuery();
            }
        }

        /// <summary>Chay lenh tra ve mot gia tri don (COUNT, MAX, SCOPE_IDENTITY...).</summary>
        public static object ExecuteScalar(string sql, CommandType type, params SqlParameter[] ps)
        {
            using (SqlConnection cnn = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand(sql, cnn))
            {
                cmd.CommandType = type;
                if (ps != null) cmd.Parameters.AddRange(ps);
                cnn.Open();
                return cmd.ExecuteScalar();
            }
        }

        /// <summary>Chay lenh tra ve bang du lieu (mo hinh ngat ket noi).</summary>
        public static DataTable ExecuteDataTable(string sql, CommandType type, params SqlParameter[] ps)
        {
            using (SqlConnection cnn = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand(sql, cnn))
            {
                cmd.CommandType = type;
                if (ps != null) cmd.Parameters.AddRange(ps);

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    return dt;
                }
            }
        }
    }
}
