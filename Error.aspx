<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Error.aspx.cs"
    Inherits="WebApp.ErrorPage" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Có lỗi xảy ra</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="tp-card card-narrow text-center">
        <h1 class="error-code"><asp:Literal ID="ltCode" runat="server" Text="500" /></h1>
        <p class="error-message"><asp:Literal ID="ltMessage" runat="server" /></p>
        <a class="tp-btn tp-btn-primary" href="<%= ResolveUrl("~/Default.aspx") %>">Về trang chủ</a>
    </div>

</asp:Content>
