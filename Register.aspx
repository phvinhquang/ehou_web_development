<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Register.aspx.cs"
    Inherits="WebApp.Register" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Đăng ký tài khoản</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="card" style="max-width: 720px; margin: 0 auto;">
        <div class="card-head">
            <h1>Đăng ký tài khoản khách hàng</h1>
        </div>

        <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="alert">
            <asp:Literal ID="ltMessage" runat="server" />
        </asp:Panel>

        <asp:ValidationSummary ID="vsDangKy" runat="server" CssClass="alert alert-error"
                               ValidationGroup="vgDangKy" DisplayMode="BulletList"
                               HeaderText="Vui lòng kiểm tra lại:" />

        <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnDangKy">
            <div class="form-grid">

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtUsername"
                               CssClass="lbl" Text="Tên tài khoản *" />
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control"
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
                    <asp:TextBox ID="txtHoTen" runat="server" CssClass="form-control"
                                 MaxLength="100" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtHoTen"
                        ValidationGroup="vgDangKy" Display="None"
                        ErrorMessage="Vui lòng nhập họ và tên." />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtPassword"
                               CssClass="lbl" Text="Mật khẩu *" />
                    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control"
                                 TextMode="Password" MaxLength="100" />
                    <span class="help">Tối thiểu 6 ký tự, phải có cả chữ và số.</span>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword"
                        ValidationGroup="vgDangKy" Display="None"
                        ErrorMessage="Vui lòng nhập mật khẩu." />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtPassword2"
                               CssClass="lbl" Text="Nhập lại mật khẩu *" />
                    <asp:TextBox ID="txtPassword2" runat="server" CssClass="form-control"
                                 TextMode="Password" MaxLength="100" />
                    <asp:CompareValidator runat="server" ControlToValidate="txtPassword2"
                        ControlToCompare="txtPassword" ValidationGroup="vgDangKy"
                        Display="None" ErrorMessage="Hai lần nhập mật khẩu không giống nhau." />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtEmail"
                               CssClass="lbl" Text="Email *" />
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control"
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
                    <asp:TextBox ID="txtDienThoai" runat="server" CssClass="form-control"
                                 MaxLength="20" />
                    <span class="help">Dùng để liên hệ khi giao hàng.</span>
                </div>

                <div class="form-group rong">
                    <asp:Label runat="server" AssociatedControlID="txtDiaChi"
                               CssClass="lbl" Text="Địa chỉ giao hàng" />
                    <asp:TextBox ID="txtDiaChi" runat="server" CssClass="form-control"
                                 MaxLength="250" />
                    <span class="help">Sẽ được điền sẵn khi bạn đặt hàng. Có thể bỏ trống và nhập sau.</span>
                </div>

            </div>

            <div class="form-actions">
                <asp:Button ID="btnDangKy" runat="server" CssClass="btn btn-primary"
                            Text="Đăng ký" ValidationGroup="vgDangKy"
                            OnClick="btnDangKy_Click" />
                <asp:Button ID="btnBoQua" runat="server" CssClass="btn"
                            Text="Xóa form" CausesValidation="false"
                            OnClick="btnBoQua_Click" />
                <a class="btn" href="<%= ResolveUrl("~/Login.aspx") %>">Đã có tài khoản</a>
            </div>
        </asp:Panel>
    </div>

</asp:Content>
