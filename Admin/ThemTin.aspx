<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ThemTin.aspx.cs"
    Inherits="WebApp.Admin.ThemTin" MasterPageFile="~/MasterPages/Admin.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">
    <asp:Literal ID="ltPageTitle" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="card-head" style="margin:0 0 18px; border:1px solid var(--vien);
                                  border-radius:var(--goc);">
        <h1><asp:Literal ID="ltTieuDe" runat="server" /></h1>
        <a class="tp-btn tp-btn-small" href="<%= ResolveUrl("~/Admin/QLTin.aspx") %>">
            ← Về danh sách</a>
    </div>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <asp:ValidationSummary ID="vsTin" runat="server" CssClass="tp-alert tp-alert-error"
                           ValidationGroup="vgTin" DisplayMode="BulletList"
                           HeaderText="Vui lòng kiểm tra lại:" />

    <asp:Panel ID="pnlForm" runat="server">
        <div class="tp-card">
            <div class="form-grid">

                <div class="form-group rong">
                    <asp:Label runat="server" AssociatedControlID="txtTieuDe"
                               CssClass="lbl" Text="Tiêu đề *" />
                    <asp:TextBox ID="txtTieuDe" runat="server" CssClass="tp-input"
                                 MaxLength="250" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTieuDe"
                        ValidationGroup="vgTin" Display="None"
                        ErrorMessage="Vui lòng nhập tiêu đề bài viết." />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="ddlChuyenMuc"
                               CssClass="lbl" Text="Chuyên mục *" />
                    <asp:DropDownList ID="ddlChuyenMuc" runat="server"
                                      CssClass="tp-input" />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtDuongDan"
                               CssClass="lbl" Text="Đường dẫn" />
                    <asp:TextBox ID="txtDuongDan" runat="server" CssClass="tp-input"
                                 MaxLength="280" />
                    <span class="help">Bỏ trống thì tự sinh từ tiêu đề.</span>
                </div>

                <div class="form-group rong">
                    <asp:Label runat="server" AssociatedControlID="txtTomTat"
                               CssClass="lbl" Text="Tóm tắt" />
                    <asp:TextBox ID="txtTomTat" runat="server" CssClass="tp-input"
                                 TextMode="MultiLine" MaxLength="500" />
                    <span class="help">Văn bản thuần. Bỏ trống thì cắt từ nội dung.</span>
                </div>

                <div class="form-group rong">
                    <asp:Label runat="server" AssociatedControlID="txtNoiDung"
                               CssClass="lbl" Text="Nội dung (HTML) *" />
                    <asp:TextBox ID="txtNoiDung" runat="server"
                                 CssClass="tp-input editor-area" TextMode="MultiLine" />
                    <span class="help">
                        Nhận thẻ HTML để định dạng bài viết. Nội dung đi qua bộ lọc
                        danh sách trắng trước khi lưu: thẻ định dạng được giữ,
                        mã kịch bản bị loại bỏ.</span>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtNoiDung"
                        ValidationGroup="vgTin" Display="None"
                        ErrorMessage="Vui lòng nhập nội dung bài viết." />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="ddlTrangThai"
                               CssClass="lbl" Text="Trạng thái" />
                    <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="tp-input">
                        <asp:ListItem Value="1" Text="Bản nháp" Selected="True" />
                        <asp:ListItem Value="2" Text="Đã đăng" />
                    </asp:DropDownList>
                    <span class="help">Bản nháp không hiển thị trên website.</span>
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="chkNoiBat"
                               CssClass="lbl" Text="Nổi bật" />
                    <asp:CheckBox ID="chkNoiBat" runat="server"
                                  Text=" Ưu tiên hiện ở khối tin trên trang chủ" />
                </div>

                <div class="form-group rong">
                    <asp:Label runat="server" AssociatedControlID="txtAnh"
                               CssClass="lbl" Text="Ảnh đại diện" />
                    <asp:TextBox ID="txtAnh" runat="server" CssClass="tp-input"
                                 MaxLength="250"
                                 placeholder="Static/images/ten-tep.jpg" />
                    <span class="help">Đường dẫn tương đối trong thư mục
                        <code>Static/images/</code>. Bỏ trống thì thẻ tin hiện khối
                        màu kèm tên chuyên mục.</span>
                </div>

            </div>

            <div class="form-actions">
                <asp:Button ID="btnLuu" runat="server" data-mot-lan="" CssClass="tp-btn tp-btn-primary"
                            Text="Lưu bài viết" ValidationGroup="vgTin"
                            OnClick="btnLuu_Click" />
                <asp:Button ID="btnBoQua" runat="server" CssClass="tp-btn"
                            Text="Viết bài mới" CausesValidation="false"
                            OnClick="btnBoQua_Click" />
            </div>
        </div>
    </asp:Panel>

</asp:Content>
