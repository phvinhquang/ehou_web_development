using System;
using System.Collections.Generic;
using System.Web.UI;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Gio hang. Du lieu nam trong Session; gia va ton kho DOC LAI TU CSDL
    /// moi lan hien trang - xem chu thich trong GioHangBLL.
    /// </summary>
    public partial class GioHang : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) LoadData();
        }

        private void LoadData()
        {
            try
            {
                string canhBao;
                List<GioHangItemModel> ds = GioHangBLL.DocChiTiet(out canhBao);

                if (!string.IsNullOrEmpty(canhBao))
                {
                    /* Gio hang co thay doi do ton kho tut xuong - bao ngay o
                       day thay vi de khach den buoc dat hang moi biet. */
                    ShowMessage(canhBao, false);
                }

                pnlGio.Visible = ds.Count > 0;
                pnlTrong.Visible = ds.Count == 0;

                if (ds.Count == 0) return;

                gvGio.DataSource = ds;
                gvGio.DataBind();

                ltSoMatHang.Text = ds.Count + " mặt hàng";
                ltTongSoLuong.Text = GioHangBLL.TongSoLuong.ToString();
                ltTongTien.Text = HienThi.Tien(GioHangBLL.TongTien(ds));
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                ShowMessage("Không tải được giỏ hàng. Vui lòng thử lại.", false);
            }
        }

        /// <summary>
        /// Cap nhat so luong cua moi dong. Doc lai gia tri tu chinh o nhap
        /// trong tung dong GridView thay vi tin vao ViewState.
        /// </summary>
        protected void btnCapNhat_Click(object sender, EventArgs e)
        {
            List<string> loi = new List<string>();

            foreach (GridViewRow r in gvGio.Rows)
            {
                if (r.RowType != DataControlRowType.DataRow) continue;

                object khoa = gvGio.DataKeys[r.RowIndex].Value;
                if (khoa == null) continue;

                TextBox txt = r.FindControl("txtSoLuong") as TextBox;
                if (txt == null) continue;

                int sl;
                if (!int.TryParse(txt.Text, out sl))
                {
                    loi.Add("Số lượng không hợp lệ.");
                    continue;
                }

                string e1;
                if (!GioHangBLL.DatSoLuong(Convert.ToInt32(khoa), sl, out e1))
                {
                    loi.Add(e1);
                }
            }

            LoadData();

            if (loi.Count > 0)
            {
                ShowMessage(string.Join(" ", loi.ToArray()), false);
            }
            else
            {
                ShowMessage("Đã cập nhật giỏ hàng.", true);
            }
        }

        protected void gvGio_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Bo") return;

            int ma;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out ma)) return;

            GioHangBLL.Bo(ma);
            LoadData();
            ShowMessage("Đã bỏ sản phẩm khỏi giỏ hàng.", true);
        }

        protected void btnXoaHet_Click(object sender, EventArgs e)
        {
            GioHangBLL.XoaHet();
            LoadData();
            ShowMessage("Đã xóa toàn bộ giỏ hàng.", true);
        }

        protected void btnThanhToan_Click(object sender, EventArgs e)
        {
            if (GioHangBLL.SoMatHang == 0)
            {
                LoadData();
                ShowMessage("Giỏ hàng đang trống.", false);
                return;
            }

            Response.Redirect("~/Pages/ThanhToan.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "tp-alert tp-alert-ok" : "tp-alert tp-alert-error";
            ltMessage.Text = ValidationHelper.Clean(message);
        }
    }
}
