<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs"
    Inherits="WebApp.Login" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Đăng nhập</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="auth-page">
    <div class="tp-card card-narrow">
        <h1 class="page-title">Đăng nhập</h1>
        <p class="auth-sub">Đăng nhập để quản lý thông tin và dịch vụ của công ty.</p>

        <%-- Validator dat Display="None" de thong bao CHI hien trong summary.
             Tron lan Display="Dynamic" va summary la nguyen nhan summary chay lung tung. --%>
        <asp:ValidationSummary ID="vsLogin" runat="server"
            ValidationGroup="vgLogin"
            ShowSummary="true"
            HeaderText="Vui lòng kiểm tra lại:"
            DisplayMode="BulletList"
            CssClass="tp-alert tp-alert-error" />

        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="tp-alert tp-alert-error">
            <asp:Literal ID="ltError" runat="server" />
        </asp:Panel>

        <div class="form-group">
            <asp:Label ID="lblUsername" runat="server" AssociatedControlID="txtUsername"
                       Text="Tài khoản" CssClass="form-label" />
            <asp:TextBox ID="txtUsername" runat="server" MaxLength="50" CssClass="tp-input" />
            <asp:RequiredFieldValidator ID="rfvUsername" runat="server"
                ControlToValidate="txtUsername"
                ErrorMessage="Không được thiếu tài khoản"
                ValidationGroup="vgLogin"
                Display="None" />
        </div>

        <div class="form-group">
            <asp:Label ID="lblPassword" runat="server" AssociatedControlID="txtPassword"
                       Text="Mật khẩu" CssClass="form-label" />
            <span class="pw-wrap">
                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password"
                         MaxLength="100" CssClass="tp-input" />
                <button type="button" class="pw-toggle" data-hien-matkhau="<%= txtPassword.ClientID %>" aria-label="Hiện mật khẩu" aria-pressed="false">
                    <svg class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8Z"/><circle cx="12" cy="12" r="3"/></svg>
                    <svg class="icon-eye-off" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 0 1-4.24-4.24"/><path d="M6.61 6.61A18.5 18.5 0 0 0 1 12s4 8 11 8a9.77 9.77 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>
                </button>
            </span>
            <asp:RequiredFieldValidator ID="rfvPassword" runat="server"
                ControlToValidate="txtPassword"
                ErrorMessage="Không được thiếu mật khẩu"
                ValidationGroup="vgLogin"
                Display="None" />
        </div>

        <div class="form-group">
            <asp:CheckBox ID="chkGhiNho" runat="server" CssClass="form-check"
                          Text=" Ghi nhớ đăng nhập trên máy này" />
            <span class="form-hint">Chỉ tick khi đây là máy riêng của bạn.</span>
        </div>

        <div class="form-actions">
            <asp:Button ID="btnLogin" runat="server" data-mot-lan="" Text="Đăng nhập"
                        ValidationGroup="vgLogin" OnClick="btnLogin_Click"
                        CssClass="tp-btn tp-btn-primary" />
            <%-- Nut phu BAT BUOC co CausesValidation="false", neu khong validator se chan --%>
            <asp:Button ID="btnBoQua" runat="server" Text="Đặt lại"
                        CausesValidation="false" OnClick="btnBoQua_Click"
                        CssClass="tp-btn" />
        </div>

        <p class="form-foot">Chưa có tài khoản? <a href="<%= ResolveUrl("~/Register.aspx") %>">Đăng ký</a></p>
    </div>
    </div>

</asp:Content>
