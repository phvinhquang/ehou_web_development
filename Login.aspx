<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs"
    Inherits="WebApp.Login" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Đăng nhập</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="card card-narrow">
        <h1 class="page-title">Đăng nhập</h1>

        <%-- Validator dat Display="None" de thong bao CHI hien trong summary.
             Tron lan Display="Dynamic" va summary la nguyen nhan summary chay lung tung. --%>
        <asp:ValidationSummary ID="vsLogin" runat="server"
            ValidationGroup="vgLogin"
            ShowSummary="true"
            HeaderText="Vui lòng kiểm tra lại:"
            DisplayMode="BulletList"
            CssClass="alert alert-error" />

        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-error">
            <asp:Literal ID="ltError" runat="server" />
        </asp:Panel>

        <div class="form-group">
            <asp:Label ID="lblUsername" runat="server" AssociatedControlID="txtUsername"
                       Text="Tài khoản" CssClass="form-label" />
            <asp:TextBox ID="txtUsername" runat="server" MaxLength="50" CssClass="form-control" />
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
                         MaxLength="100" CssClass="form-control" />
                <button type="button" class="pw-toggle" data-hien-matkhau="<%= txtPassword.ClientID %>" aria-label="Hiện mật khẩu" aria-pressed="false">Hiện</button>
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
            <asp:Button ID="btnLogin" runat="server" Text="Đăng nhập"
                        ValidationGroup="vgLogin" OnClick="btnLogin_Click"
                        CssClass="btn btn-primary" />
            <%-- Nut phu BAT BUOC co CausesValidation="false", neu khong validator se chan --%>
            <asp:Button ID="btnBoQua" runat="server" Text="Nhập lại"
                        CausesValidation="false" OnClick="btnBoQua_Click"
                        CssClass="btn" />
        </div>

        <p class="form-foot">Chưa có tài khoản? <a href="<%= ResolveUrl("~/Register.aspx") %>">Đăng ký</a></p>
    </div>


    <script>
        // Nut hien/an mat khau. Web Forms dung <input type="password">, doi
        // thuoc tinh type la du - khong dung tao o thu hai vi se lam hong
        // postback va lo mat khau trong ViewState.
        (function () {
            'use strict';
            var ds = document.querySelectorAll('[data-hien-matkhau]');
            for (var i = 0; i < ds.length; i++) {
                (function (nut) {
                    nut.addEventListener('click', function () {
                        var o = document.getElementById(nut.getAttribute('data-hien-matkhau'));
                        if (!o) return;
                        var dangAn = o.type === 'password';
                        o.type = dangAn ? 'text' : 'password';
                        nut.textContent = dangAn ? 'Ẩn' : 'Hiện';
                        nut.setAttribute('aria-label',
                            dangAn ? 'Ẩn mật khẩu' : 'Hiện mật khẩu');
                        nut.setAttribute('aria-pressed', dangAn ? 'true' : 'false');
                        o.focus();
                    });
                })(ds[i]);
            }
        })();
    </script>

</asp:Content>
