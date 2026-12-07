<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ChiTietLinhVuc.aspx.cs"
    Inherits="WebApp.Pages.ChiTietLinhVuc" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">
    <asp:Literal ID="ltPageTitle" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="breadcrumb">
        <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
        <asp:Literal ID="ltBreadcrumb" runat="server" />
    </div>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert tp-alert-error">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <asp:Panel ID="pnlLinhVuc" runat="server">
        <div class="tp-card" style="max-width:860px;">
            <h1><asp:Literal ID="ltTen" runat="server" /></h1>
            <p class="tin-tomtat"><asp:Literal ID="ltMoTaNgan" runat="server" /></p>

            <%-- Ket xuat HTML NGUYEN VAN. An toan nam o luc GHI:
                 LinhVucBLL.ChuanBi() loc bang HtmlSanitizer.Loc(). --%>
            <div class="noidung-html">
                <asp:Literal ID="ltNoiDung" runat="server" Mode="PassThrough" />
            </div>
        </div>

        <%-- ---------------- San pham thuoc linh vuc ---------------- --%>
        <asp:Panel ID="pnlSanPham" runat="server" Visible="false">
            <div class="section-head">
                <h2>Sản phẩm và dịch vụ trong lĩnh vực này</h2>
                <a href="<%= ResolveUrl("~/Pages/DanhSachSanPham.aspx") %>">Xem tất cả →</a>
            </div>

            <asp:Repeater ID="rptSanPham" runat="server">
                <HeaderTemplate><div class="sanpham-grid"></HeaderTemplate>
                <ItemTemplate>
                    <article class="sp-card">
                        <a class="sp-anh" data-label='<%# Server.HtmlEncode(Eval("TenLoai").ToString()) %>'
                           href='<%# ResolveUrl("~/Pages/ChiTietSanPham.aspx?sp=") + Eval("DuongDan") %>'>
                            <%# TheAnh(Eval("AnhDaiDien"), Eval("TenSanPham")) %>
                        </a>
                        <div class="sp-than">
                            <span class="sp-loai"><%# Server.HtmlEncode(Eval("TenLoai").ToString()) %></span>
                            <h3><a href='<%# ResolveUrl("~/Pages/ChiTietSanPham.aspx?sp=") + Eval("DuongDan") %>'>
                                <%# Server.HtmlEncode(Eval("TenSanPham").ToString()) %></a></h3>
                            <div class="sp-gia">
                                <span class="gia"><%# HienThi.Tien(Eval("GiaBan")) %></span>
                                <div class='<%# HienThi.LopKho(Eval("LaDichVu"), Eval("TonKho")) %>'>
                                    <%# HienThi.NhanKho(Eval("LaDichVu"), Eval("TonKho")) %></div>
                            </div>
                        </div>
                    </article>
                </ItemTemplate>
                <FooterTemplate></div></FooterTemplate>
            </asp:Repeater>
        </asp:Panel>
    </asp:Panel>

</asp:Content>
