using System;
using System.Data;
using System.Text;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;

namespace WebApp.Admin
{
    /// <summary>Bao cao ban hang. CHI Admin.</summary>
    public partial class BaoCaoBanHang : BasePage
    {
        private const int TOP_SAN_PHAM = 10;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;

            if (!IsPostBack)
            {
                TinhTongQuan();
                LoadData();
            }
        }

        private DateTime? DocNgay(TextBox o)
        {
            DateTime d;
            return DateTime.TryParse(o.Text, out d) ? (DateTime?)d : null;
        }

        private void TinhTongQuan()
        {
            try
            {
                DataRow r = BaoCaoBLL.TongQuan();
                if (r == null) return;

                ltDoanhThu.Text = HienThi.Tien(r["TongDoanhThu"]);
                ltSanPham.Text = Convert.ToString(r["SanPhamDangBan"]);
                ltHetHang.Text = Convert.ToString(r["SanPhamHetHang"]);
                ltLienHe.Text = Convert.ToString(r["LienHeChuaXuLy"]);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
            }
        }

        private void LoadData()
        {
            try
            {
                DateTime? tu = DocNgay(txtTuNgay);
                DateTime? den = DocNgay(txtDenNgay);

                DataTable thang = BaoCaoBLL.DoanhThuTheoThang(tu, den);
                gvThang.DataSource = thang;
                gvThang.DataBind();
                pnlThangTrong.Visible = thang.Rows.Count == 0;

                DataTable top = BaoCaoBLL.TopSanPham(tu, den, TOP_SAN_PHAM);
                gvTop.DataSource = top;
                gvTop.DataBind();
                pnlTopTrong.Visible = top.Rows.Count == 0;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowMessage("Không tải được báo cáo.", false);
            }
        }

        protected void btnXem_Click(object sender, EventArgs e)
        {
            LoadData();
        }

        protected void btnXuatCsv_Click(object sender, EventArgs e)
        {
            try
            {
                DateTime? tu = DocNgay(txtTuNgay);
                DateTime? den = DocNgay(txtDenNgay);

                DataTable thang = BaoCaoBLL.DoanhThuTheoThang(tu, den);
                DataTable top = BaoCaoBLL.TopSanPham(tu, den, TOP_SAN_PHAM);

                var sb = new StringBuilder();

                /* Hai bang trong MOT tep, cach nhau bang mot dong trong va mot
                   dong tieu de moi. Excel mo ra van doc duoc, va nguoi dung
                   chi phai tai mot tep. */
                sb.AppendLine("DOANH THU THEO THANG");
                sb.AppendLine("Nam;Thang;So don;So san pham ban;Doanh thu");

                foreach (DataRow r in thang.Rows)
                {
                    sb.AppendLine(string.Join(";", new[]
                    {
                        O(r["Nam"]), O(r["Thang"]), O(r["SoDon"]),
                        O(r["SoSanPhamBan"]), O(r["DoanhThu"])
                    }));
                }

                sb.AppendLine();
                sb.AppendLine("SAN PHAM BAN CHAY");
                sb.AppendLine("Ten san pham;Ma SKU;Loai;So luong ban;So don;Doanh thu");

                foreach (DataRow r in top.Rows)
                {
                    sb.AppendLine(string.Join(";", new[]
                    {
                        O(r["TenSanPham"]), O(r["MaSKU"]), O(r["TenLoai"]),
                        O(r["SoLuongBan"]), O(r["SoDon"]), O(r["DoanhThu"])
                    }));
                }

                string ten = "BaoCaoBanHang_"
                             + DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".csv";

                // BOM BAT BUOC: thieu no thi Excel tren Windows doc tep theo bang
                // ma ANSI va toan bo tieng Viet thanh ky tu rac.
                //
                // Ghep BOM va noi dung thanh MOT mang roi ghi mot lan, va khai
                // bao Content-Length. Ghi lam hai lan roi Flush khien ASP.NET
                // gui kieu chunked, va do dai tung khoi lot ca vao tep tai ve.
                byte[] bom = Encoding.UTF8.GetPreamble();
                byte[] than = Encoding.UTF8.GetBytes(sb.ToString());
                byte[] tep = new byte[bom.Length + than.Length];
                Array.Copy(bom, 0, tep, 0, bom.Length);
                Array.Copy(than, 0, tep, bom.Length, than.Length);

                Response.Clear();
                Response.ContentType = "text/csv";
                Response.Charset = "utf-8";
                Response.AddHeader("Content-Disposition",
                                   "attachment; filename=\"" + ten + "\"");
                Response.AddHeader("Content-Length", tep.Length.ToString());
                Response.BinaryWrite(tep);
                Response.Flush();
                Response.SuppressContent = true;   // chan phan HTML cua trang
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowMessage("Không xuất được tệp CSV. Vui lòng thử lại.", false);
            }
        }

        /// <summary>
        /// Chuan bi mot o cho tep CSV: boc dau nhay, nhan doi dau nhay ben
        /// trong, va chan CSV injection bang cach them dau nhay don truoc cac
        /// o bat dau bang = + - @ (Excel se hieu la cong thuc).
        /// </summary>
        private static string O(object o)
        {
            string s = o == null || o == DBNull.Value
                       ? string.Empty : o.ToString();

            if (s.Length > 0 && "=+-@".IndexOf(s[0]) >= 0) s = "'" + s;

            return "\"" + s.Replace("\"", "\"\"") + "\"";
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "alert alert-ok" : "alert alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
