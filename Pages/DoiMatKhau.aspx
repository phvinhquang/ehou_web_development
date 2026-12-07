<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="DoiMatKhau.aspx.cs"
    Inherits="WebApp.Pages.DoiMatKhau" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Đổi mật khẩu</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="auth-page">
    <div class="tp-card card-narrow">
        <h1 class="page-title">Đổi mật khẩu</h1>

        <asp:ValidationSummary ID="vsDoiMK" runat="server"
            ValidationGroup="vgDoiMK"
            ShowSummary="true"
            HeaderText="Vui lòng kiểm tra lại:"
            DisplayMode="BulletList"
            CssClass="tp-alert tp-alert-error" />

        <asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tp-alert tp-alert-ok">
            <asp:Literal ID="ltOk" runat="server" />
        </asp:Panel>
        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="tp-alert tp-alert-error">
            <asp:Literal ID="ltError" runat="server" />
        </asp:Panel>

        <div class="form-group">
            <asp:Label ID="lblCu" runat="server" AssociatedControlID="txtCu"
                       Text="Mật khẩu hiện tại" CssClass="form-label" />
            <span class="pw-wrap">
                <asp:TextBox ID="txtCu" runat="server" TextMode="Password"
                             MaxLength="100" CssClass="tp-input" autocomplete="current-password" />
                <button type="button" class="pw-toggle" data-hien-matkhau="<%= txtCu.ClientID %>" aria-label="Hiện mật khẩu" aria-pressed="false">
                    <svg class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8Z"/><circle cx="12" cy="12" r="3"/></svg>
                    <svg class="icon-eye-off" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 0 1-4.24-4.24"/><path d="M6.61 6.61A18.5 18.5 0 0 0 1 12s4 8 11 8a9.77 9.77 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>
                </button>
            </span>
            <asp:RequiredFieldValidator ID="rfvCu" runat="server"
                ControlToValidate="txtCu"
                ErrorMessage="Không được thiếu mật khẩu hiện tại"
                ValidationGroup="vgDoiMK"
                Display="None" />
        </div>

        <div class="form-group">
            <asp:Label ID="lblMoi" runat="server" AssociatedControlID="txtMoi"
                       Text="Mật khẩu mới" CssClass="form-label" />
            <span class="pw-wrap">
                <asp:TextBox ID="txtMoi" runat="server" TextMode="Password"
                             MaxLength="100" CssClass="tp-input" autocomplete="new-password" />
                <button type="button" class="pw-toggle" data-hien-matkhau="<%= txtMoi.ClientID %>" aria-label="Hiện mật khẩu" aria-pressed="false">
                    <svg class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8Z"/><circle cx="12" cy="12" r="3"/></svg>
                    <svg class="icon-eye-off" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 0 1-4.24-4.24"/><path d="M6.61 6.61A18.5 18.5 0 0 0 1 12s4 8 11 8a9.77 9.77 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>
                </button>
            </span>
            <asp:RequiredFieldValidator ID="rfvMoi" runat="server"
                ControlToValidate="txtMoi"
                ErrorMessage="Không được thiếu mật khẩu mới"
                ValidationGroup="vgDoiMK"
                Display="None" />
            <span class="form-hint">Tối thiểu 6 ký tự, có cả chữ và số.</span>
        </div>

        <div class="form-group">
            <asp:Label ID="lblNhacLai" runat="server" AssociatedControlID="txtNhacLai"
                       Text="Nhắc lại mật khẩu mới" CssClass="form-label" />
            <span class="pw-wrap">
                <asp:TextBox ID="txtNhacLai" runat="server" TextMode="Password"
                             MaxLength="100" CssClass="tp-input" autocomplete="new-password" />
                <button type="button" class="pw-toggle" data-hien-matkhau="<%= txtNhacLai.ClientID %>" aria-label="Hiện mật khẩu" aria-pressed="false">
                    <svg class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8Z"/><circle cx="12" cy="12" r="3"/></svg>
                    <svg class="icon-eye-off" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 0 1-4.24-4.24"/><path d="M6.61 6.61A18.5 18.5 0 0 0 1 12s4 8 11 8a9.77 9.77 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>
                </button>
            </span>
            <asp:CompareValidator ID="cvMoi" runat="server"
                ControlToValidate="txtNhacLai"
                ControlToCompare="txtMoi"
                ErrorMessage="Hai mật khẩu mới không giống nhau"
                ValidationGroup="vgDoiMK"
                Display="None" />
        </div>

        <div class="form-actions">
            <asp:Button ID="btnDoi" runat="server" data-mot-lan="" Text="Đổi mật khẩu"
                        ValidationGroup="vgDoiMK" OnClick="btnDoi_Click"
                        CssClass="tp-btn tp-btn-primary" />
            <a class="tp-btn" href="<%= ResolveUrl("~/Default.aspx") %>">Quay lại</a>
        </div>
    </div>
    </div>

</asp:Content>
