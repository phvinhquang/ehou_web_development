<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="DonCuaToi.aspx.cs"
    Inherits="WebApp.Pages.DonCuaToi" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Đơn của tôi</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="tp-card">
        <div class="card-head">
            <h1>Đơn hàng của tôi</h1>
            <a class="tp-btn tp-btn-small" href="<%= ResolveUrl("~/Pages/TraCuuDon.aspx") %>">
                Tra cứu bằng mã đơn</a>
        </div>

        <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
            <asp:Literal ID="ltMessage" runat="server" />
        </asp:Panel>

        <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
            <p>Bạn chưa có đơn hàng nào.</p>
            <a class="tp-btn tp-btn-primary" href="<%= ResolveUrl("~/Pages/DanhSachSanPham.aspx") %>">
                Xem sản phẩm</a>
        </asp:Panel>

        <div class="table-scroll">
            <asp:Repeater ID="rptDon" runat="server">
                <HeaderTemplate>
                    <table class="grid">
                        <thead><tr>
                            <th>Mã đơn</th><th>Ngày đặt</th><th>Mặt hàng</th>
                            <th>Tổng tiền</th><th>Trạng thái</th><th></th>
                        </tr></thead><tbody>
                </HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td style="font-family:Consolas, monospace;">
                            <%# Server.HtmlEncode(Eval("MaDonHienThi").ToString()) %></td>
                        <td><%# Eval("NgayDat", "{0:dd/MM/yyyy HH:mm}") %></td>
                        <td class="giua"><%# Eval("SoMatHang") %></td>
                        <td class="so"><strong><%# HienThi.Tien(Eval("TongTien")) %></strong></td>
                        <td><%# HienThi.NhanTrangThaiDon(Eval("TrangThai")) %></td>
                        <td class="giua">
                            <a class="tp-btn tp-btn-small"
                               href='<%# ResolveUrl("~/Pages/TraCuuDon.aspx?ma=") + Eval("MaDonHienThi") %>'>
                                Xem</a>
                        </td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate></tbody></table></FooterTemplate>
            </asp:Repeater>
        </div>
    </div>

</asp:Content>
