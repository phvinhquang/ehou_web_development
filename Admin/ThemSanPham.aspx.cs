using System;
using System.IO;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Them va sua san pham.
    ///
    /// Day la mot trong bon trang duoc tat Request Validation trong Web.config,
    /// vi o mo ta chi tiet nhan HTML. Bu lai, noi dung BAT BUOC di qua
    /// HtmlSanitizer.Loc() trong SanPhamBLL.ChuanBi() truoc khi xuong CSDL.
    /// </summary>
    public partial class ThemSanPham : BasePage
    {
        private const int ANH_TOI_DA = 4 * 1024 * 1024;

        private int MaSanPham
        {
            get { return ViewState["Ma"] == null ? 0 : (int)ViewState["Ma"]; }
            set { ViewState["Ma"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;

            if (IsPostBack) return;

            NapDanhMuc();

            int ma;
            if (int.TryParse(Request.QueryString["ma"], out ma) && ma > 0)
            {
                MaSanPham = ma;
                NapSanPham(ma);
            }
            else
            {
                ltPageTitle.Text = "Thêm sản phẩm";
                ltTieuDe.Text = "Thêm sản phẩm";
            }

            CapNhatOTonKho();
        }

        private void NapDanhMuc()
        {
            ddlLoai.Items.Clear();
            foreach (LoaiSanPhamModel l in LoaiSanPhamBLL.GetAll(false))
            {
                string ten = l.Cap == 1 ? "— " + l.TenLoai : l.TenLoai;
                ddlLoai.Items.Add(new ListItem(ten, l.MaLoai.ToString()));
            }

            ddlLinhVuc.Items.Clear();
            ddlLinhVuc.Items.Add(new ListItem("(Không thuộc lĩnh vực nào)", "0"));
            foreach (LinhVucModel lv in LinhVucBLL.GetAll(false))
            {
                ddlLinhVuc.Items.Add(new ListItem(lv.TenLinhVuc,
                                                  lv.MaLinhVuc.ToString()));
            }
        }

        private void NapSanPham(int ma)
        {
            SanPhamModel m = SanPhamBLL.GetById(ma);
            if (m == null)
            {
                pnlForm.Visible = false;
                ShowMessage("Không tìm thấy sản phẩm.", false);
                return;
            }

            ltPageTitle.Text = "Sửa sản phẩm";
            ltTieuDe.Text = "Sửa sản phẩm";

            txtTen.Text = m.TenSanPham;
            txtSKU.Text = m.MaSKU;
            txtDuongDan.Text = m.DuongDan;
            txtMoTaNgan.Text = m.MoTaNgan;
            txtNoiDung.Text = m.NoiDung;
            txtDonGia.Text = ((long)m.DonGia).ToString();
            txtGiaKM.Text = m.GiaKhuyenMai.HasValue
                            ? ((long)m.GiaKhuyenMai.Value).ToString() : string.Empty;
            txtTonKho.Text = m.TonKho.HasValue ? m.TonKho.Value.ToString() : "0";

            chkDichVu.Checked = m.LaDichVu;
            chkNoiBat.Checked = m.NoiBat;

            ChonTrongDanhSach(ddlLoai, m.MaLoai);
            ChonTrongDanhSach(ddlLinhVuc,
                              m.MaLinhVuc.HasValue ? m.MaLinhVuc.Value : 0);
            ChonTrongDanhSach(ddlTrangThai, m.TrangThai);

            hdnAnh.Value = m.AnhDaiDien;
            if (!string.IsNullOrEmpty(m.AnhDaiDien))
            {
                ltAnhHienTai.Text = Server.HtmlEncode(m.AnhDaiDien);
                pnlAnhHienTai.Visible = true;
            }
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

        protected void chkDichVu_CheckedChanged(object sender, EventArgs e)
        {
            CapNhatOTonKho();
        }

        /// <summary>
        /// Dich vu thi khoa o ton kho lai. Rang buoc CK_tblSanPham_KhoDV duoi
        /// CSDL bat buoc TonKho phai NULL khi LaDichVu = 1, nen de o do mo ma
        /// nhap so chi lam nguoi dung tuong la co tac dung.
        /// </summary>
        private void CapNhatOTonKho()
        {
            txtTonKho.Enabled = !chkDichVu.Checked;
            if (chkDichVu.Checked) txtTonKho.Text = string.Empty;
        }

        protected void btnLuu_Click(object sender, EventArgs e)
        {
            Page.Validate("vgSP");
            if (!Page.IsValid) return;

            try
            {
                string anh = hdnAnh.Value;

                if (fuAnh.HasFile)
                {
                    string loi;
                    string moi = LuuAnh(out loi);
                    if (moi == null)
                    {
                        ShowMessage(loi, false);
                        return;
                    }
                    anh = moi;
                }

                int maLinhVuc;
                int.TryParse(ddlLinhVuc.SelectedValue, out maLinhVuc);

                decimal donGia, giaKM;
                decimal.TryParse(txtDonGia.Text, out donGia);
                bool coKM = decimal.TryParse(txtGiaKM.Text, out giaKM);

                int tonKho;
                int.TryParse(txtTonKho.Text, out tonKho);

                int maLoai;
                int.TryParse(ddlLoai.SelectedValue, out maLoai);

                byte trangThai;
                byte.TryParse(ddlTrangThai.SelectedValue, out trangThai);

                SanPhamModel m = new SanPhamModel
                {
                    MaSanPham = MaSanPham,
                    MaLoai = maLoai,
                    MaLinhVuc = maLinhVuc > 0 ? (int?)maLinhVuc : null,
                    TenSanPham = txtTen.Text,
                    DuongDan = txtDuongDan.Text,
                    MaSKU = txtSKU.Text,
                    MoTaNgan = txtMoTaNgan.Text,
                    NoiDung = txtNoiDung.Text,
                    AnhDaiDien = anh,
                    DonGia = donGia,
                    GiaKhuyenMai = coKM ? (decimal?)giaKM : null,
                    TonKho = chkDichVu.Checked ? (int?)null : tonKho,
                    LaDichVu = chkDichVu.Checked,
                    NoiBat = chkNoiBat.Checked,
                    TrangThai = trangThai
                };

                string error;

                if (MaSanPham > 0)
                {
                    if (!SanPhamBLL.Update(m, out error))
                    {
                        ShowMessage(error, false);
                        return;
                    }
                    hdnAnh.Value = anh;
                    ShowMessage("Đã cập nhật sản phẩm.", true);
                }
                else
                {
                    int ma = SanPhamBLL.Insert(m, out error);
                    if (ma <= 0)
                    {
                        ShowMessage(error, false);
                        return;
                    }
                    MaSanPham = ma;
                    hdnAnh.Value = anh;
                    ltTieuDe.Text = "Sửa sản phẩm";
                    ShowMessage("Đã thêm sản phẩm.", true);
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                ShowMessage("Không lưu được sản phẩm. Vui lòng thử lại.", false);
            }
        }

        /// <summary>
        /// Luu anh dai dien. Tra ve duong dan tuong doi, hoac null kem loi.
        /// </summary>
        private string LuuAnh(out string loi)
        {
            loi = string.Empty;

            if (fuAnh.PostedFile == null || fuAnh.PostedFile.ContentLength == 0)
            {
                loi = "Không đọc được tệp ảnh.";
                return null;
            }

            if (fuAnh.PostedFile.ContentLength > ANH_TOI_DA)
            {
                loi = "Ảnh vượt quá " + (ANH_TOI_DA / 1024 / 1024) + " MB.";
                return null;
            }

            string ext = Path.GetExtension(fuAnh.FileName);
            ext = string.IsNullOrEmpty(ext) ? string.Empty : ext.ToLowerInvariant();

            if (ext != ".jpg" && ext != ".jpeg" && ext != ".png"
                && ext != ".gif" && ext != ".webp")
            {
                loi = "Chỉ nhận ảnh JPG, PNG, GIF hoặc WebP.";
                return null;
            }

            byte[] dau = new byte[12];
            try
            {
                var s = fuAnh.PostedFile.InputStream;
                s.Position = 0;
                int doc = s.Read(dau, 0, dau.Length);
                s.Position = 0;

                if (doc < dau.Length)
                {
                    loi = "Tệp quá nhỏ, không phải ảnh hợp lệ.";
                    return null;
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                loi = "Không đọc được tệp ảnh.";
                return null;
            }

            if (!LaAnhThat(dau))
            {
                loi = "Tệp không phải là ảnh. Đổi phần mở rộng thành .jpg "
                    + "không làm cho một tệp khác trở thành ảnh.";
                return null;
            }

            // Ten tep do MAY CHU sinh, khong dung ten nguoi dung gui len:
            // ten do co the chua "..\" de ghi ra ngoai thu muc dinh truoc.
            string ten = DateTime.Now.ToString("yyyyMMddHHmmss")
                       + "_" + SecurityHelper.GenerateToken().Substring(0, 8)
                       + ext;

            try
            {
                string thuMuc = Server.MapPath("~/Static/images/");
                if (!Directory.Exists(thuMuc)) Directory.CreateDirectory(thuMuc);

                fuAnh.PostedFile.SaveAs(Path.Combine(thuMuc, ten));
                return "Static/images/" + ten;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                loi = "Không lưu được ảnh lên máy chủ.";
                return null;
            }
        }

        /// <summary>
        /// Doi chieu may byte dau tep voi chu ky cua tung dinh dang anh.
        /// Kiem theo NOI DUNG chu khong theo phan mo rong: mot tep .aspx doi
        /// ten thanh .jpg van co phan mo rong hop le.
        /// </summary>
        private static bool LaAnhThat(byte[] d)
        {
            // JPEG: FF D8 FF
            if (d[0] == 0xFF && d[1] == 0xD8 && d[2] == 0xFF) return true;

            // PNG: 89 50 4E 47 0D 0A 1A 0A
            if (d[0] == 0x89 && d[1] == 0x50 && d[2] == 0x4E && d[3] == 0x47
                && d[4] == 0x0D && d[5] == 0x0A && d[6] == 0x1A && d[7] == 0x0A)
                return true;

            // GIF: 47 49 46 38
            if (d[0] == 0x47 && d[1] == 0x49 && d[2] == 0x46 && d[3] == 0x38)
                return true;

            // WebP: "RIFF" .... "WEBP"
            if (d[0] == 0x52 && d[1] == 0x49 && d[2] == 0x46 && d[3] == 0x46
                && d[8] == 0x57 && d[9] == 0x45 && d[10] == 0x42 && d[11] == 0x50)
                return true;

            return false;
        }

        protected void btnBoQua_Click(object sender, EventArgs e)
        {
            Response.Redirect("~/Admin/ThemSanPham.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "alert alert-ok" : "alert alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
