<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ThemSanPham.aspx.cs"
    Inherits="WebApp.Admin.ThemSanPham" MasterPageFile="~/MasterPages/Admin.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">
    <asp:Literal ID="ltPageTitle" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="card-head" style="margin:0 0 18px; border:1px solid var(--vien);
                                  border-radius:var(--goc);">
        <h1><asp:Literal ID="ltTieuDe" runat="server" /></h1>
        <a class="btn btn-nho" href="<%= ResolveUrl("~/Admin/QLSanPham.aspx") %>">
            ← Về danh sách</a>
    </div>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <asp:ValidationSummary ID="vsSanPham" runat="server" CssClass="alert alert-error"
                           ValidationGroup="vgSP" DisplayMode="BulletList"
                           HeaderText="Vui lòng kiểm tra lại:" />

    <asp:Panel ID="pnlForm" runat="server">
        <div class="card">
            <div class="form-grid">

                <div class="form-group rong">
                    <asp:Label runat="server" AssociatedControlID="txtTen"
                               CssClass="lbl" Text="Tên sản phẩm *" />
                    <asp:TextBox ID="txtTen" runat="server" CssClass="form-control"
                                 MaxLength="200" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTen"
                        ValidationGroup="vgSP" Display="None"
                        ErrorMessage="Vui lòng nhập tên sản phẩm." />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtSKU"
                               CssClass="lbl" Text="Mã SKU *" />
                    <asp:TextBox ID="txtSKU" runat="server" CssClass="form-control"
                                 MaxLength="40" />
                    <span class="help">Duy nhất trên toàn hệ thống.</span>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtSKU"
                        ValidationGroup="vgSP" Display="None"
                        ErrorMessage="Vui lòng nhập mã SKU." />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtDuongDan"
                               CssClass="lbl" Text="Đường dẫn" />
                    <asp:TextBox ID="txtDuongDan" runat="server" CssClass="form-control"
                                 MaxLength="230" />
                    <span class="help">Bỏ trống thì tự sinh từ tên sản phẩm.</span>
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="ddlLoai"
                               CssClass="lbl" Text="Loại sản phẩm *" />
                    <asp:DropDownList ID="ddlLoai" runat="server" CssClass="form-control" />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="ddlLinhVuc"
                               CssClass="lbl" Text="Lĩnh vực" />
                    <asp:DropDownList ID="ddlLinhVuc" runat="server" CssClass="form-control" />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtDonGia"
                               CssClass="lbl" Text="Đơn giá (đ) *" />
                    <asp:TextBox ID="txtDonGia" runat="server" CssClass="form-control"
                                 TextMode="Number" Text="0" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDonGia"
                        ValidationGroup="vgSP" Display="None"
                        ErrorMessage="Vui lòng nhập đơn giá." />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtGiaKM"
                               CssClass="lbl" Text="Giá khuyến mãi (đ)" />
                    <asp:TextBox ID="txtGiaKM" runat="server" CssClass="form-control"
                                 TextMode="Number" />
                    <span class="help">Bỏ trống nếu không khuyến mãi. Phải nhỏ hơn đơn giá.</span>
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="chkDichVu"
                               CssClass="lbl" Text="Loại hàng" />
                    <asp:CheckBox ID="chkDichVu" runat="server" AutoPostBack="true"
                                  Text=" Đây là dịch vụ (không quản lý tồn kho)"
                                  OnCheckedChanged="chkDichVu_CheckedChanged" />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtTonKho"
                               CssClass="lbl" Text="Tồn kho" />
                    <asp:TextBox ID="txtTonKho" runat="server" CssClass="form-control"
                                 TextMode="Number" Text="0" />
                    <span class="help">Dịch vụ không có tồn kho.</span>
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="ddlTrangThai"
                               CssClass="lbl" Text="Trạng thái" />
                    <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="form-control">
                        <asp:ListItem Value="1" Text="Ẩn" />
                        <asp:ListItem Value="2" Text="Đang bán" Selected="True" />
                        <asp:ListItem Value="3" Text="Ngừng bán" />
                    </asp:DropDownList>
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="chkNoiBat"
                               CssClass="lbl" Text="Nổi bật" />
                    <asp:CheckBox ID="chkNoiBat" runat="server"
                                  Text=" Hiện ở khối sản phẩm nổi bật trên trang chủ" />
                </div>

                <div class="form-group rong">
                    <asp:Label runat="server" AssociatedControlID="txtMoTaNgan"
                               CssClass="lbl" Text="Mô tả ngắn" />
                    <asp:TextBox ID="txtMoTaNgan" runat="server" CssClass="form-control"
                                 TextMode="MultiLine" MaxLength="500" />
                    <span class="help">Văn bản thuần, không nhận thẻ HTML. Bỏ trống thì
                        cắt từ mô tả chi tiết.</span>
                </div>

                <div class="form-group rong">
                    <asp:Label runat="server" AssociatedControlID="txtNoiDung"
                               CssClass="lbl" Text="Mô tả chi tiết (HTML)" />
                    <asp:TextBox ID="txtNoiDung" runat="server"
                                 CssClass="form-control editor-area"
                                 TextMode="MultiLine" />
                    <span class="help">
                        Nhận thẻ HTML để trình bày bảng thông số và danh sách đặc tính.
                        Nội dung đi qua bộ lọc danh sách trắng trước khi lưu:
                        thẻ định dạng được giữ, mã kịch bản bị loại bỏ.</span>
                </div>

                <div class="form-group rong">
                    <asp:Label runat="server" AssociatedControlID="fuAnh"
                               CssClass="lbl" Text="Ảnh đại diện" />
                    <asp:FileUpload ID="fuAnh" runat="server" CssClass="form-control" />
                    <span class="help">JPG, PNG, GIF hoặc WebP, tối đa 4 MB.
                        Ảnh được kiểm theo chữ ký tệp, không theo phần mở rộng.</span>
                    <asp:HiddenField ID="hdnAnh" runat="server" />
                    <asp:Panel ID="pnlAnhHienTai" runat="server" Visible="false"
                               CssClass="help" Style="margin-top:6px;">
                        Ảnh hiện tại: <asp:Literal ID="ltAnhHienTai" runat="server" />
                    </asp:Panel>
                </div>

            </div>

            <div class="form-actions">
                <asp:Button ID="btnLuu" runat="server" CssClass="btn btn-primary"
                            Text="Lưu sản phẩm" ValidationGroup="vgSP"
                            OnClick="btnLuu_Click" />
                <asp:Button ID="btnBoQua" runat="server" CssClass="btn"
                            Text="Xóa form" CausesValidation="false"
                            OnClick="btnBoQua_Click" />
            </div>
        </div>
    </asp:Panel>

</asp:Content>
