<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Register.aspx.cs"
    Inherits="WebApp.Register" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Đăng ký tài khoản</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="auth-page">
    <div class="tp-card card-narrow card-wide">
        <div class="card-head">
            <h1>Đăng ký tài khoản khách hàng</h1>
        </div>
        <p class="auth-sub">Tạo tài khoản để theo dõi đơn hàng và yêu cầu dịch vụ.</p>

        <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
            <asp:Literal ID="ltMessage" runat="server" />
        </asp:Panel>

        <asp:ValidationSummary ID="vsDangKy" runat="server" CssClass="tp-alert tp-alert-error"
                               ValidationGroup="vgDangKy" DisplayMode="BulletList"
                               HeaderText="Vui lòng kiểm tra lại:" />

        <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnDangKy">
            <div class="form-grid">

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtUsername"
                               CssClass="lbl" Text="Tên tài khoản *" />
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="tp-input"
                                 MaxLength="50" />
                    <span class="help">3–50 ký tự, chỉ gồm chữ, số và dấu gạch dưới.</span>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername"
                        ValidationGroup="vgDangKy" Display="None"
                        ErrorMessage="Vui lòng nhập tên tài khoản." />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtUsername"
                        ValidationGroup="vgDangKy" Display="None"
                        ValidationExpression="^[A-Za-z0-9_]{3,50}$"
                        ErrorMessage="Tên tài khoản chỉ gồm chữ, số, dấu gạch dưới và dài 3–50 ký tự." />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtHoTen"
                               CssClass="lbl" Text="Họ và tên *" />
                    <asp:TextBox ID="txtHoTen" runat="server" CssClass="tp-input"
                                 MaxLength="100" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtHoTen"
                        ValidationGroup="vgDangKy" Display="None"
                        ErrorMessage="Vui lòng nhập họ và tên." />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtPassword"
                               CssClass="lbl" Text="Mật khẩu *" />
                    <span class="pw-wrap">
                        <asp:TextBox ID="txtPassword" runat="server" CssClass="tp-input"
                                     TextMode="Password" MaxLength="100" />
                        <button type="button" class="pw-toggle" data-hien-matkhau="<%= txtPassword.ClientID %>" aria-label="Hiện mật khẩu" aria-pressed="false">
                            <svg class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8Z"/><circle cx="12" cy="12" r="3"/></svg>
                            <svg class="icon-eye-off" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 0 1-4.24-4.24"/><path d="M6.61 6.61A18.5 18.5 0 0 0 1 12s4 8 11 8a9.77 9.77 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>
                        </button>
                    </span>
                    <span class="help">Tối thiểu 6 ký tự, phải có cả chữ và số.</span>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword"
                        ValidationGroup="vgDangKy" Display="None"
                        ErrorMessage="Vui lòng nhập mật khẩu." />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtPassword2"
                               CssClass="lbl" Text="Nhập lại mật khẩu *" />
                    <span class="pw-wrap">
                        <asp:TextBox ID="txtPassword2" runat="server" CssClass="tp-input"
                                     TextMode="Password" MaxLength="100" />
                        <button type="button" class="pw-toggle" data-hien-matkhau="<%= txtPassword2.ClientID %>" aria-label="Hiện mật khẩu" aria-pressed="false">
                            <svg class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8Z"/><circle cx="12" cy="12" r="3"/></svg>
                            <svg class="icon-eye-off" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 0 1-4.24-4.24"/><path d="M6.61 6.61A18.5 18.5 0 0 0 1 12s4 8 11 8a9.77 9.77 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>
                        </button>
                    </span>
                    <asp:CompareValidator runat="server" ControlToValidate="txtPassword2"
                        ControlToCompare="txtPassword" ValidationGroup="vgDangKy"
                        Display="None" ErrorMessage="Hai lần nhập mật khẩu không giống nhau." />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtEmail"
                               CssClass="lbl" Text="Email *" />
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="tp-input"
                                 TextMode="Email" MaxLength="100" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail"
                        ValidationGroup="vgDangKy" Display="None"
                        ErrorMessage="Vui lòng nhập email." />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail"
                        ValidationGroup="vgDangKy" Display="None"
                        ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                        ErrorMessage="Email không hợp lệ." />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtDienThoai"
                               CssClass="lbl" Text="Số điện thoại" />
                    <asp:TextBox ID="txtDienThoai" runat="server" CssClass="tp-input"
                                 MaxLength="20" />
                    <span class="help">Dùng để liên hệ khi giao hàng.</span>
                </div>

                <div class="form-group rong">
                    <asp:Label runat="server" AssociatedControlID="txtDiaChi"
                               CssClass="lbl" Text="Địa chỉ giao hàng" />
                    <asp:TextBox ID="txtDiaChi" runat="server" CssClass="tp-input"
                                 MaxLength="250" />
                    <span class="help">Sẽ được điền sẵn khi bạn đặt hàng. Có thể bỏ trống và nhập sau.</span>
                </div>

            </div>

            <div class="form-actions">
                <asp:Button ID="btnDangKy" runat="server" data-mot-lan="" CssClass="tp-btn tp-btn-primary"
                            Text="Đăng ký" ValidationGroup="vgDangKy"
                            OnClick="btnDangKy_Click" />
                <asp:Button ID="btnBoQua" runat="server" CssClass="tp-btn"
                            Text="Đặt lại" CausesValidation="false"
                            OnClick="btnBoQua_Click" />
                <a class="tp-btn tp-btn-ghost" href="<%= ResolveUrl("~/Login.aspx") %>">Đã có tài khoản</a>
            </div>
        </asp:Panel>
    </div>
    </div>

</asp:Content>
