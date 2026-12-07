<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="LienHe.aspx.cs"
    Inherits="WebApp.Pages.LienHe" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Liên hệ</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="breadcrumb">
        <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a> › Liên hệ
    </div>

    <div class="gio-layout">

        <div class="tp-card" style="margin:0;">
            <div class="card-head"><h1>Gửi liên hệ</h1></div>

            <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
                <asp:Literal ID="ltMessage" runat="server" />
            </asp:Panel>

            <asp:ValidationSummary ID="vsLienHe" runat="server" CssClass="tp-alert tp-alert-error"
                                   ValidationGroup="vgLienHe" DisplayMode="BulletList"
                                   HeaderText="Vui lòng kiểm tra lại:" />

            <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnGui">
                <div class="form-grid">
                    <div class="form-group">
                        <asp:Label runat="server" AssociatedControlID="txtHoTen"
                                   CssClass="lbl" Text="Họ và tên *" />
                        <asp:TextBox ID="txtHoTen" runat="server" CssClass="tp-input"
                                     MaxLength="100" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtHoTen"
                            ValidationGroup="vgLienHe" Display="None"
                            ErrorMessage="Vui lòng nhập họ và tên." />
                    </div>

                    <div class="form-group">
                        <asp:Label runat="server" AssociatedControlID="txtEmail"
                                   CssClass="lbl" Text="Email *" />
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="tp-input"
                                     TextMode="Email" MaxLength="100" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail"
                            ValidationGroup="vgLienHe" Display="None"
                            ErrorMessage="Vui lòng nhập email." />
                        <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail"
                            ValidationGroup="vgLienHe" Display="None"
                            ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                            ErrorMessage="Email không hợp lệ." />
                    </div>

                    <div class="form-group">
                        <asp:Label runat="server" AssociatedControlID="txtDienThoai"
                                   CssClass="lbl" Text="Số điện thoại" />
                        <asp:TextBox ID="txtDienThoai" runat="server" CssClass="tp-input"
                                     MaxLength="20" />
                    </div>

                    <div class="form-group">
                        <asp:Label runat="server" AssociatedControlID="txtChuDe"
                                   CssClass="lbl" Text="Chủ đề *" />
                        <asp:TextBox ID="txtChuDe" runat="server" CssClass="tp-input"
                                     MaxLength="200" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtChuDe"
                            ValidationGroup="vgLienHe" Display="None"
                            ErrorMessage="Vui lòng nhập chủ đề." />
                    </div>

                    <div class="form-group rong">
                        <asp:Label runat="server" AssociatedControlID="txtNoiDung"
                                   CssClass="lbl" Text="Nội dung *" />
                        <asp:TextBox ID="txtNoiDung" runat="server" CssClass="tp-input"
                                     TextMode="MultiLine" MaxLength="2000"
                                     Style="min-height:150px;" />
                        <span class="help">Từ 10 đến 2000 ký tự. Vui lòng gửi bằng văn bản
                            thường, ô này không nhận thẻ HTML.</span>
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtNoiDung"
                            ValidationGroup="vgLienHe" Display="None"
                            ErrorMessage="Vui lòng nhập nội dung liên hệ." />
                    </div>
                </div>

                <div class="form-actions">
                    <asp:Button ID="btnGui" runat="server" data-mot-lan="" CssClass="tp-btn tp-btn-primary"
                                Text="Gửi liên hệ" ValidationGroup="vgLienHe"
                                OnClick="btnGui_Click" />
                    <asp:Button ID="btnBoQua" runat="server" CssClass="tp-btn"
                                Text="Xóa form" CausesValidation="false"
                                OnClick="btnBoQua_Click" />
                </div>
            </asp:Panel>
        </div>

        <div>
            <div class="tp-card">
                <div class="card-head"><h2>Thông tin liên hệ</h2></div>
                <table class="sp-thongso">
                    <tr><th scope="row">Hotline</th><td>1900 6868</td></tr>
                    <tr><th scope="row">Email</th><td>info@tanphat.example</td></tr>
                    <tr><th scope="row">Văn phòng</th>
                        <td>Tầng 4, số 12 Lê Thánh Tông, Hoàn Kiếm, Hà Nội</td></tr>
                    <tr><th scope="row">Nhà máy</th>
                        <td>KCN Yên Mỹ, Hưng Yên</td></tr>
                    <tr><th scope="row">Giờ làm việc</th>
                        <td>Thứ Hai – Thứ Sáu, 8h00 – 17h30</td></tr>
                </table>
            </div>
        </div>

    </div>

</asp:Content>
