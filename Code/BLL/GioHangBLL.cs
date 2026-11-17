using System;
using System.Collections.Generic;
using System.Web;
using WebApp.DAL;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Gio hang. Nam trong Session, KHONG co bang tuong ung trong CSDL.
    ///
    /// VI SAO KHONG DUNG BANG: mot bang gio hang se day len rat nhieu dong
    /// cua khach xem roi bo di, va phai co viec don dep dinh ky. Gio hang
    /// trong Session tu mat khi phien het han, khong de lai gi.
    ///
    /// DIEU QUAN TRONG: Session CHI GIU ma san pham va so luong.
    /// GIA va TON KHO duoc DOC LAI TU CSDL moi lan hien gio hang. Neu cat ca
    /// gia vao Session thi khach mo gio hang tu hom truoc se thay gia cu, va
    /// gia do khong con dung nua. Gia chinh thuc chi duoc chot mot lan duy
    /// nhat, trong sp_DonHang_DatHang.
    /// </summary>
    public static class GioHangBLL
    {
        private const string KHOA_SESSION = "GioHang";

        /// <summary>Toi da 99 mot mat hang - chan nguoi go 99999 vao o so luong.</summary>
        public const int SO_LUONG_TOI_DA = 99;

        /// <summary>Ma san pham -> so luong. Day la TOAN BO thu duoc cat vao Session.</summary>
        private static Dictionary<int, int> Kho
        {
            get
            {
                HttpContext ctx = HttpContext.Current;
                Dictionary<int, int> d = ctx.Session[KHOA_SESSION]
                                         as Dictionary<int, int>;
                if (d == null)
                {
                    d = new Dictionary<int, int>();
                    ctx.Session[KHOA_SESSION] = d;
                }
                return d;
            }
        }

        /// <summary>So mat hang khac nhau trong gio - dung cho so tren bieu tuong gio.</summary>
        public static int SoMatHang
        {
            get { return Kho.Count; }
        }

        public static int TongSoLuong
        {
            get
            {
                int n = 0;
                foreach (int sl in Kho.Values) n += sl;
                return n;
            }
        }

        /// <summary>
        /// Them vao gio. Tra ve false kem loi neu san pham khong ban hoac
        /// khong du ton kho.
        /// </summary>
        public static bool Them(int maSanPham, int soLuong, out string error)
        {
            error = string.Empty;

            if (soLuong < 1)
            {
                error = "Số lượng phải lớn hơn 0.";
                return false;
            }

            SanPhamModel sp = SanPhamDAL.GetById(maSanPham);
            if (sp == null || sp.TrangThai != SanPhamBLL.TT_DANG_BAN)
            {
                error = "Sản phẩm không còn được bán.";
                return false;
            }

            Dictionary<int, int> d = Kho;
            int daCo = d.ContainsKey(maSanPham) ? d[maSanPham] : 0;
            int moi = daCo + soLuong;

            if (moi > SO_LUONG_TOI_DA)
            {
                error = "Mỗi sản phẩm chỉ đặt được tối đa "
                        + SO_LUONG_TOI_DA + " trong một đơn.";
                return false;
            }

            /* Kiem ton kho ngay khi them de bao som cho khach. Day CHI la
               tien loi: gio hang co the nam trong Session hang gio, ton kho
               thay doi trong khoang do. Phep kiem that nam trong
               sp_DonHang_DatHang, chay trong transaction co khoa. */
            if (!sp.LaDichVu && sp.TonKho.HasValue && moi > sp.TonKho.Value)
            {
                error = "Sản phẩm \"" + sp.TenSanPham + "\" chỉ còn "
                        + sp.TonKho.Value + " sản phẩm.";
                return false;
            }

            d[maSanPham] = moi;
            return true;
        }

        /// <summary>Dat lai so luong. So luong bang 0 thi bo mat hang khoi gio.</summary>
        public static bool DatSoLuong(int maSanPham, int soLuong, out string error)
        {
            error = string.Empty;

            if (soLuong <= 0)
            {
                Bo(maSanPham);
                return true;
            }

            if (soLuong > SO_LUONG_TOI_DA)
            {
                error = "Mỗi sản phẩm chỉ đặt được tối đa "
                        + SO_LUONG_TOI_DA + " trong một đơn.";
                return false;
            }

            SanPhamModel sp = SanPhamDAL.GetById(maSanPham);
            if (sp == null || sp.TrangThai != SanPhamBLL.TT_DANG_BAN)
            {
                error = "Sản phẩm không còn được bán.";
                return false;
            }

            if (!sp.LaDichVu && sp.TonKho.HasValue && soLuong > sp.TonKho.Value)
            {
                error = "Sản phẩm \"" + sp.TenSanPham + "\" chỉ còn "
                        + sp.TonKho.Value + " sản phẩm.";
                return false;
            }

            Kho[maSanPham] = soLuong;
            return true;
        }

        public static void Bo(int maSanPham)
        {
            if (Kho.ContainsKey(maSanPham)) Kho.Remove(maSanPham);
        }

        public static void XoaHet()
        {
            HttpContext.Current.Session[KHOA_SESSION] = new Dictionary<int, int>();
        }

        /// <summary>
        /// Doc gio hang day du: gia va ton kho DOC LAI TU CSDL, khong lay tu
        /// Session.
        ///
        /// Mat hang khong con ban thi bi BO khoi gio va bao lai cho nguoi
        /// dung, thay vi de nam do roi den buoc thanh toan moi bao loi.
        /// </summary>
        public static List<GioHangItemModel> DocChiTiet(out string canhBao)
        {
            canhBao = string.Empty;
            List<GioHangItemModel> ds = new List<GioHangItemModel>();
            List<int> boDi = new List<int>();
            List<string> ten = new List<string>();

            foreach (KeyValuePair<int, int> kv in new Dictionary<int, int>(Kho))
            {
                SanPhamModel sp = SanPhamDAL.GetById(kv.Key);

                if (sp == null || sp.TrangThai != SanPhamBLL.TT_DANG_BAN)
                {
                    boDi.Add(kv.Key);
                    if (sp != null) ten.Add(sp.TenSanPham);
                    continue;
                }

                int sl = kv.Value;

                /* Ton kho tut xuong duoi so trong gio thi ha so luong xuong
                   cho bang ton kho, khong bo han mat hang. */
                if (!sp.LaDichVu && sp.TonKho.HasValue && sl > sp.TonKho.Value)
                {
                    sl = sp.TonKho.Value;
                    if (sl <= 0)
                    {
                        boDi.Add(kv.Key);
                        ten.Add(sp.TenSanPham);
                        continue;
                    }
                    Kho[kv.Key] = sl;
                    ten.Add(sp.TenSanPham + " (đã giảm còn " + sl + ")");
                }

                ds.Add(new GioHangItemModel
                {
                    MaSanPham = sp.MaSanPham,
                    TenSanPham = sp.TenSanPham,
                    MaSKU = sp.MaSKU,
                    DuongDan = sp.DuongDan,
                    AnhDaiDien = sp.AnhDaiDien,
                    GiaBan = sp.GiaBan,
                    SoLuong = sl,
                    LaDichVu = sp.LaDichVu,
                    TonKho = sp.TonKho,
                    ThanhTien = sp.GiaBan * sl
                });
            }

            foreach (int ma in boDi) Bo(ma);

            if (ten.Count > 0)
            {
                canhBao = "Giỏ hàng đã được cập nhật lại theo tồn kho hiện tại: "
                          + string.Join(", ", ten.ToArray()) + ".";
            }

            return ds;
        }

        public static decimal TongTien(IList<GioHangItemModel> ds)
        {
            decimal t = 0;
            foreach (GioHangItemModel it in ds) t += it.ThanhTien;
            return t;
        }
    }
}
