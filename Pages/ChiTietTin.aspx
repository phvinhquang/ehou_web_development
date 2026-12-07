<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ChiTietTin.aspx.cs"
    Inherits="WebApp.Pages.ChiTietTin" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">
    <asp:Literal ID="ltPageTitle" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="breadcrumb">
        <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
        <a href="<%= ResolveUrl("~/Pages/DanhSachTin.aspx") %>"> › Tin tức</a>
        <asp:Literal ID="ltBreadcrumb" runat="server" />
    </div>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert tp-alert-error">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <asp:Panel ID="pnlTin" runat="server" CssClass="tp-card tin-detail">
        <div class="tin-meta">
            <span class="cm"><asp:Literal ID="ltChuyenMuc" runat="server" /></span>
            <span><asp:Literal ID="ltNgay" runat="server" /></span>
            <span><asp:Literal ID="ltLuotXem" runat="server" /> lượt xem</span>
        </div>

        <h1><asp:Literal ID="ltTieuDe" runat="server" /></h1>
        <p class="tin-tomtat"><asp:Literal ID="ltTomTat" runat="server" /></p>
        <div class="tin-meta">
            <span>Người viết: <strong><asp:Literal ID="ltTacGia" runat="server" /></strong></span>
        </div>

        <asp:Panel ID="pnlAnh" runat="server" Visible="false" CssClass="article-hero"
                   Style="margin:16px 0;">
            <asp:Literal ID="ltAnh" runat="server" Mode="PassThrough" />
        </asp:Panel>

        <%-- ==============================================================
             THAN BAI - ket xuat HTML NGUYEN VAN.

             An toan cua cho nay KHONG nam o day ma nam o luc GHI: moi noi
             dung deu di qua HtmlSanitizer.Loc() trong TinBLL.ChuanBi() truoc
             khi xuong CSDL. Xem chu thich day du trong HtmlSanitizer.cs.
             ============================================================== --%>
        <div class="noidung-html">
            <asp:Literal ID="ltNoiDung" runat="server" Mode="PassThrough" />
        </div>
    </asp:Panel>

    <asp:Panel ID="pnlKhac" runat="server" Visible="false">
        <div class="section-head"><h2>Tin khác</h2></div>
        <asp:Repeater ID="rptKhac" runat="server">
            <HeaderTemplate><div class="tin-grid"></HeaderTemplate>
            <ItemTemplate>
                <article class="tin-card">
                    <a class="tin-anh" data-label='<%# Server.HtmlEncode(Eval("TenChuyenMuc").ToString()) %>'
                       href='<%# ResolveUrl("~/Pages/ChiTietTin.aspx?tin=") + Eval("DuongDan") %>'>
                        <%# TheAnh(Eval("AnhDaiDien"), Eval("TieuDe")) %>
                    </a>
                    <div class="tin-than">
                        <div class="tin-meta">
                            <span><%# Eval("NgayDang", "{0:dd/MM/yyyy}") %></span>
                        </div>
                        <h3><a href='<%# ResolveUrl("~/Pages/ChiTietTin.aspx?tin=") + Eval("DuongDan") %>'>
                            <%# Server.HtmlEncode(Eval("TieuDe").ToString()) %></a></h3>
                    </div>
                </article>
            </ItemTemplate>
            <FooterTemplate></div></FooterTemplate>
        </asp:Repeater>
    </asp:Panel>

</asp:Content>
