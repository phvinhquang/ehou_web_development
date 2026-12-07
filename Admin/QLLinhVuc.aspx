<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="QLLinhVuc.aspx.cs"
    Inherits="WebApp.Admin.QLLinhVuc" MasterPageFile="~/MasterPages/Admin.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Lĩnh vực hoạt động</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Lĩnh vực hoạt động</h1>
    <p class="help" style="margin-bottom:18px;">
        Nội dung giới thiệu lĩnh vực nhận thẻ HTML và đi qua bộ lọc danh sách
        trắng trước khi lưu.</p>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <div class="tp-card">
        <div class="card-head"><h2>Danh sách</h2></div>
        <div class="table-scroll">
            <asp:GridView ID="gvLinhVuc" runat="server" AutoGenerateColumns="false"
                          CssClass="grid" GridLines="None" UseAccessibleHeader="true"
                          DataKeyNames="MaLinhVuc" OnRowCommand="gvLinhVuc_RowCommand">
                <Columns>
                    <asp:TemplateField HeaderText="Tên lĩnh vực">
                        <ItemTemplate>
                            <strong><%# Server.HtmlEncode(Eval("TenLinhVuc").ToString()) %></strong>
                            <div class="help"><%# Server.HtmlEncode(Eval("MoTaNgan").ToString()) %></div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="DuongDan" HeaderText="Đường dẫn" />
                    <asp:TemplateField HeaderText="Sản phẩm">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# Eval("SoSanPham") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Thứ tự">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# Eval("ThuTu") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Kích hoạt">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate>
                            <%# Convert.ToBoolean(Eval("KichHoat"))
                                ? "<span class=\"nhan nhan-xong\">Bật</span>"
                                : "<span class=\"nhan nhan-an\">Tắt</span>" %>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate>
                            <asp:LinkButton ID="lbSua" runat="server" CssClass="tp-btn tp-btn-small"
                                            Text="Sửa" CommandName="Sua"
                                            CommandArgument='<%# Eval("MaLinhVuc") %>' />
                            <asp:LinkButton ID="lbXoa" runat="server" CssClass="tp-btn tp-btn-small tp-btn-danger"
                                            Text="Xóa" CommandName="Xoa"
                                            CommandArgument='<%# Eval("MaLinhVuc") %>'
                                            OnClientClick="return confirm('Xóa lĩnh vực này? Lĩnh vực còn sản phẩm sẽ chỉ bị tắt kích hoạt.');" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <div class="tp-card">
        <div class="card-head">
            <h2><asp:Literal ID="ltTieuDeForm" runat="server" Text="Thêm lĩnh vực" /></h2>
            <asp:Button ID="btnBoQua" runat="server" CssClass="tp-btn tp-btn-small"
                        Text="Thêm mới" CausesValidation="false"
                        OnClick="btnBoQua_Click" />
        </div>

        <asp:ValidationSummary ID="vsLV" runat="server" CssClass="tp-alert tp-alert-error"
                               ValidationGroup="vgLV" DisplayMode="BulletList"
                               HeaderText="Vui lòng kiểm tra lại:" />

        <div class="form-grid">
            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtTen"
                           CssClass="lbl" Text="Tên lĩnh vực *" />
                <asp:TextBox ID="txtTen" runat="server" CssClass="tp-input"
                             MaxLength="150" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTen"
                    ValidationGroup="vgLV" Display="None"
                    ErrorMessage="Vui lòng nhập tên lĩnh vực." />
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtDuongDan"
                           CssClass="lbl" Text="Đường dẫn" />
                <asp:TextBox ID="txtDuongDan" runat="server" CssClass="tp-input"
                             MaxLength="180" />
                <span class="help">Bỏ trống thì tự sinh từ tên.</span>
            </div>

            <div class="form-group rong">
                <asp:Label runat="server" AssociatedControlID="txtMoTaNgan"
                           CssClass="lbl" Text="Mô tả ngắn" />
                <asp:TextBox ID="txtMoTaNgan" runat="server" CssClass="tp-input"
                             TextMode="MultiLine" MaxLength="400" />
                <span class="help">Hiện trên thẻ lĩnh vực ở trang chủ. Văn bản thuần.</span>
            </div>

            <div class="form-group rong">
                <asp:Label runat="server" AssociatedControlID="txtNoiDung"
                           CssClass="lbl" Text="Nội dung giới thiệu (HTML)" />
                <asp:TextBox ID="txtNoiDung" runat="server"
                             CssClass="tp-input editor-area" TextMode="MultiLine" />
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtThuTu"
                           CssClass="lbl" Text="Thứ tự" />
                <asp:TextBox ID="txtThuTu" runat="server" CssClass="tp-input"
                             TextMode="Number" Text="0" />
            </div>

            <div class="form-group">
                <asp:CheckBox ID="chkKichHoat" runat="server" Checked="true"
                              Text=" Kích hoạt" />
            </div>
        </div>

        <div class="form-actions">
            <asp:Button ID="btnLuu" runat="server" data-mot-lan="" CssClass="tp-btn tp-btn-primary"
                        Text="Lưu" ValidationGroup="vgLV" OnClick="btnLuu_Click" />
        </div>
    </div>

</asp:Content>
