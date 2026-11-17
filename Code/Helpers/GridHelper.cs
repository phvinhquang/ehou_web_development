using System;
using System.Data;
using System.Web.UI.WebControls;

namespace WebApp.Helpers
{
    /// <summary>
    /// Sap xep cho nhung GridView nap CA bang vao bo nho.
    ///
    /// Trang cau hoi KHONG dung lop nay: no phan trang duoi CSDL nen chi giu
    /// mot trang du lieu, sap xep tren do se ra thu tu sai. Sap xep cua trang
    /// do nam trong sp_CauHoi_GetPaged.
    /// </summary>
    public static class GridHelper
    {
        /// <summary>
        /// Tinh cot va chieu sap xep moi khi nguoi dung bam vao tieu de cot.
        /// Bam lai dung cot dang sap thi dao chieu, bam cot khac thi sap tang dan.
        /// </summary>
        public static void DoiChieu(GridViewSortEventArgs e, ref string cot, ref bool giam)
        {
            if (e == null || string.IsNullOrEmpty(e.SortExpression)) return;

            if (string.Equals(cot, e.SortExpression, StringComparison.Ordinal))
            {
                giam = !giam;
            }
            else
            {
                cot = e.SortExpression;
                giam = false;
            }
        }

        /// <summary>
        /// Tra ve khung nhin da sap xep de gan vao DataSource.
        ///
        /// BAT BUOC kiem tra ten cot co that trong bang: DataView.Sort nhan mot
        /// ten khong ton tai se nem loi lam vo ca trang, va ten do den tu chuoi
        /// tren duong dan nen khong duoc tin.
        /// </summary>
        public static DataView SapXep(DataTable dt, string cot, bool giam)
        {
            if (dt == null) return null;
            if (!string.IsNullOrEmpty(cot) && dt.Columns.Contains(cot))
            {
                dt.DefaultView.Sort = cot + (giam ? " DESC" : " ASC");
            }
            return dt.DefaultView;
        }
    }
}
