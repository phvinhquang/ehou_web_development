<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="TrangTinh.aspx.cs"
    Inherits="WebApp.Pages.TrangTinh" MasterPageFile="~/MasterPages/Site.master" %>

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

    <asp:Panel ID="pnlTrang" runat="server" CssClass="tp-card" Style="max-width:860px;">
        <h1><asp:Literal ID="ltTieuDe" runat="server" /></h1>

        <%-- Noi dung do admin soan trong khu quan tri, ket xuat HTML NGUYEN
             VAN. An toan nam o luc GHI: TrangTinhBLL.ChuanBi() loc bang
             HtmlSanitizer.Loc() truoc khi xuong CSDL. --%>
        <div class="noidung-html">
            <asp:Literal ID="ltNoiDung" runat="server" Mode="PassThrough" />
        </div>

        <p class="help" style="margin-top:22px; padding-top:14px;
                               border-top:1px solid var(--vien);">
            Cập nhật lần cuối: <asp:Literal ID="ltNgay" runat="server" />
        </p>
    </asp:Panel>

</asp:Content>
