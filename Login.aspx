<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs"
    Inherits="WebApp.Login" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Đăng nhập</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="auth-page auth-split">
    <div class="auth-shell">

        <aside class="auth-banner">
            <div class="auth-banner-grid" aria-hidden="true"></div>
            <div class="auth-banner-content">
                <span class="auth-banner-kicker">Thiết bị công nghiệp · Tự động hóa</span>
                <h2 class="auth-banner-title">Quản lý toàn diện hoạt động mua hàng của bạn</h2>
                <p class="auth-banner-text">Đăng nhập để theo dõi đơn hàng, báo giá và lịch bảo hành thiết bị mọi lúc, mọi nơi.</p>
                <ul class="auth-bullets">
                    <li>
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 2v4M12 18v4M4.9 4.9l2.8 2.8M16.3 16.3l2.8 2.8M2 12h4M18 12h4M4.9 19.1l2.8-2.8M16.3 7.7l2.8-2.8"/></svg>
                        <span>Báo giá nhanh chóng</span>
                    </li>
                    <li>
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 9a2 2 0 0 1 0-4h18a2 2 0 0 1 0 4 2 2 0 0 0 0 4 2 2 0 0 1 0 4H3a2 2 0 0 1 0-4 2 2 0 0 0 0-4Z"/></svg>
                        <span>Quản lý SKU &amp; đơn hàng</span>
                    </li>
                    <li>
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10Z"/><path d="M9 12.5l2 2 4-4.5"/></svg>
                        <span>Hỗ trợ kỹ thuật 24/7</span>
                    </li>
                </ul>
            </div>
        </aside>

        <div class="auth-form-pane">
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

            <%-- DefaultButton BAT BUOC: khong co thi phim Enter se submit nut dau
                 tien tren toan trang (vi du nut "Tim" o header), dong luon trang
                 dang nhap thay vi dang nhap. Cung mau voi Register.aspx. --%>
            <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnLogin">

            <div class="form-group">
                <asp:Label ID="lblUsername" runat="server" AssociatedControlID="txtUsername"
                           Text="Tài khoản" CssClass="form-label" />
                <span class="input-icon-wrap">
                    <svg class="input-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 20c0-3.6 3.6-6.4 8-6.4s8 2.8 8 6.4"/></svg>
                    <asp:TextBox ID="txtUsername" runat="server" MaxLength="50" CssClass="tp-input" />
                </span>
                <asp:RequiredFieldValidator ID="rfvUsername" runat="server"
                    ControlToValidate="txtUsername"
                    ErrorMessage="Không được thiếu tài khoản"
                    ValidationGroup="vgLogin"
                    Display="None" />
            </div>

            <div class="form-group">
                <asp:Label ID="lblPassword" runat="server" AssociatedControlID="txtPassword"
                           Text="Mật khẩu" CssClass="form-label" />
                <span class="input-icon-wrap pw-wrap">
                    <svg class="input-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="4" y="11" width="16" height="9" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/></svg>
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

            <div class="form-row-between">
                <span class="form-check">
                    <asp:CheckBox ID="chkGhiNho" runat="server"
                                  Text=" Ghi nhớ đăng nhập trên máy này" />
                    <button type="button" class="hint-tip" title="Chỉ tick khi đây là máy riêng của bạn." aria-label="Chỉ tick khi đây là máy riêng của bạn.">?</button>
                </span>
                <a class="auth-forgot" href="<%= ResolveUrl("~/Pages/LienHe.aspx") %>">Quên mật khẩu?</a>
            </div>

            <div class="form-actions">
                <asp:Button ID="btnLogin" runat="server" data-mot-lan="" Text="Đăng nhập"
                            ValidationGroup="vgLogin" OnClick="btnLogin_Click"
                            CssClass="tp-btn tp-btn-primary auth-submit" />
            </div>

            </asp:Panel>

            <p class="form-foot">Chưa có tài khoản? <a href="<%= ResolveUrl("~/Register.aspx") %>">Đăng ký ngay</a></p>
        </div>

    </div>
    </div>

</asp:Content>
