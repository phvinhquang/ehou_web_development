<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="TraCuuDon.aspx.cs"
    Inherits="WebApp.Pages.TraCuuDon" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Tra cứu đơn hàng</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="tp-card" style="max-width:760px; margin:0 auto;">
        <div class="card-head"><h1>Tra cứu đơn hàng</h1></div>

        <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
            <asp:Literal ID="ltMessage" runat="server" />
        </asp:Panel>

        <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnTraCuu">
            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtMaDon"
                           CssClass="lbl" Text="Mã đơn hàng" />
                <asp:TextBox ID="txtMaDon" runat="server" CssClass="tp-input"
                             MaxLength="20" placeholder="Ví dụ: DH260902ABCD1234" />
                <span class="help">Mã đơn được hiển thị ngay sau khi bạn đặt hàng.
                    Không cần đăng nhập để tra cứu.</span>
            </div>
            <div class="form-actions">
                <asp:Button ID="btnTraCuu" runat="server" CssClass="tp-btn tp-btn-primary"
                            Text="Tra cứu" OnClick="btnTraCuu_Click" />
            </div>
        </asp:Panel>
    </div>

    <%-- ---------------- Ket qua ---------------- --%>
    <asp:Panel ID="pnlKetQua" runat="server" Visible="false"
               Style="max-width:760px; margin:18px auto 0;">
        <div class="tp-card">
            <div class="card-head">
                <h2>Đơn <asp:Literal ID="ltMaDon" runat="server" /></h2>
                <asp:Literal ID="ltTrangThai" runat="server" Mode="PassThrough" />
            </div>

            <table class="sp-thongso">
                <tr><th scope="row">Ngày đặt</th>
                    <td><asp:Literal ID="ltNgayDat" runat="server" /></td></tr>
                <tr><th scope="row">Người nhận</th>
                    <td><asp:Literal ID="ltHoTen" runat="server" /></td></tr>
                <tr><th scope="row">Điện thoại</th>
                    <td><asp:Literal ID="ltDienThoai" runat="server" /></td></tr>
                <tr><th scope="row">Địa chỉ giao</th>
                    <td><asp:Literal ID="ltDiaChi" runat="server" /></td></tr>
                <tr><th scope="row">Số mặt hàng</th>
                    <td><asp:Literal ID="ltSoMatHang" runat="server" /></td></tr>
                <tr><th scope="row">Tổng tiền</th>
                    <td><strong><asp:Literal ID="ltTongTien" runat="server" /></strong></td></tr>
            </table>

            <asp:Panel ID="pnlLyDoHuy" runat="server" Visible="false"
                       CssClass="tp-alert tp-alert-error">
                <strong>Lý do hủy:</strong> <asp:Literal ID="ltLyDoHuy" runat="server" />
            </asp:Panel>
        </div>

        <div class="tp-card">
            <div class="card-head"><h2>Sản phẩm trong đơn</h2></div>
            <div class="table-scroll">
                <asp:Repeater ID="rptChiTiet" runat="server">
                    <HeaderTemplate>
                        <table class="grid">
                            <thead><tr>
                                <th>Sản phẩm</th><th>Mã SKU</th>
                                <th>Đơn giá</th><th>SL</th><th>Thành tiền</th>
                            </tr></thead><tbody>
                    </HeaderTemplate>
                    <ItemTemplate>
                        <tr>
                            <td><%# Server.HtmlEncode(Eval("TenSanPham").ToString()) %></td>
                            <td class="sp-sku"><%# Server.HtmlEncode(Eval("MaSKU").ToString()) %></td>
                            <td class="so"><%# HienThi.Tien(Eval("DonGia")) %></td>
                            <td class="giua"><%# Eval("SoLuong") %></td>
                            <td class="so"><strong><%# HienThi.Tien(Eval("ThanhTien")) %></strong></td>
                        </tr>
                    </ItemTemplate>
                    <FooterTemplate></tbody></table></FooterTemplate>
                </asp:Repeater>
            </div>
            <p class="help" style="margin-top:12px;">
                Tên và giá trong bảng là giá tại thời điểm đặt hàng, không đổi
                khi công ty cập nhật giá niêm yết.</p>
        </div>

        <div class="tp-card">
            <div class="card-head"><h2>Tình trạng xử lý</h2></div>
            <asp:Repeater ID="rptLichSu" runat="server">
                <HeaderTemplate><ul class="timeline"></HeaderTemplate>
                <ItemTemplate>
                    <li>
                        <%# HienThi.NhanTrangThaiDon(Eval("TrangThaiMoi")) %>
                        <div class="khi"><%# Eval("ThoiGian", "{0:dd/MM/yyyy HH:mm}") %></div>
                    </li>
                </ItemTemplate>
                <FooterTemplate></ul></FooterTemplate>
            </asp:Repeater>
        </div>
    </asp:Panel>

</asp:Content>
