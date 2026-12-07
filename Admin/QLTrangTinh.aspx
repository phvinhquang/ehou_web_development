<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="QLTrangTinh.aspx.cs"
    Inherits="WebApp.Admin.QLTrangTinh" MasterPageFile="~/MasterPages/Admin.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Trang giới thiệu</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Trang giới thiệu</h1>
    <p class="help" style="margin-bottom:18px;">
        Nội dung các trang tĩnh nằm trong cơ sở dữ liệu, sửa được ngay trên
        website mà không cần biên dịch lại dự án.</p>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <div class="tp-card">
        <div class="card-head"><h2>Danh sách</h2></div>
        <div class="table-scroll">
            <asp:GridView ID="gvTrang" runat="server" AutoGenerateColumns="false"
                          CssClass="grid" GridLines="None" UseAccessibleHeader="true"
                          DataKeyNames="MaTrang" OnRowCommand="gvTrang_RowCommand">
                <Columns>
                    <asp:BoundField DataField="TieuDe" HeaderText="Tiêu đề" />
                    <asp:BoundField DataField="DuongDan" HeaderText="Đường dẫn" />
                    <asp:TemplateField HeaderText="Thứ tự">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# Eval("ThuTu") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Hiện menu">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# Convert.ToBoolean(Eval("HienMenu")) ? "✓" : "" %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Kích hoạt">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate>
                            <%# Convert.ToBoolean(Eval("KichHoat"))
                                ? "<span class=\"nhan nhan-xong\">Bật</span>"
                                : "<span class=\"nhan nhan-an\">Tắt</span>" %>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="NgayCapNhat" HeaderText="Cập nhật"
                                    DataFormatString="{0:dd/MM/yyyy}" />
                    <asp:TemplateField HeaderText="">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate>
                            <asp:LinkButton ID="lbSua" runat="server" CssClass="tp-btn tp-btn-small"
                                            Text="Sửa" CommandName="Sua"
                                            CommandArgument='<%# Eval("MaTrang") %>' />
                            <asp:LinkButton ID="lbXoa" runat="server" CssClass="tp-btn tp-btn-small tp-btn-danger"
                                            Text="Xóa" CommandName="Xoa"
                                            CommandArgument='<%# Eval("MaTrang") %>'
                                            OnClientClick="return confirm('Xóa trang này?');" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <div class="tp-card">
        <div class="card-head">
            <h2><asp:Literal ID="ltTieuDeForm" runat="server" Text="Thêm trang" /></h2>
            <asp:Button ID="btnBoQua" runat="server" CssClass="tp-btn tp-btn-small"
                        Text="Thêm mới" CausesValidation="false"
                        OnClick="btnBoQua_Click" />
        </div>

        <asp:ValidationSummary ID="vsTrang" runat="server" CssClass="tp-alert tp-alert-error"
                               ValidationGroup="vgTrang" DisplayMode="BulletList"
                               HeaderText="Vui lòng kiểm tra lại:" />

        <div class="form-grid">
            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtTieuDe"
                           CssClass="lbl" Text="Tiêu đề *" />
                <asp:TextBox ID="txtTieuDe" runat="server" CssClass="tp-input"
                             MaxLength="200" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTieuDe"
                    ValidationGroup="vgTrang" Display="None"
                    ErrorMessage="Vui lòng nhập tiêu đề trang." />
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtDuongDan"
                           CssClass="lbl" Text="Đường dẫn" />
                <asp:TextBox ID="txtDuongDan" runat="server" CssClass="tp-input"
                             MaxLength="180" />
                <span class="help">Bỏ trống thì tự sinh từ tiêu đề.</span>
            </div>

            <div class="form-group rong">
                <asp:Label runat="server" AssociatedControlID="txtNoiDung"
                           CssClass="lbl" Text="Nội dung (HTML) *" />
                <asp:TextBox ID="txtNoiDung" runat="server"
                             CssClass="tp-input editor-area" TextMode="MultiLine" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtNoiDung"
                    ValidationGroup="vgTrang" Display="None"
                    ErrorMessage="Vui lòng nhập nội dung trang." />
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtThuTu"
                           CssClass="lbl" Text="Thứ tự" />
                <asp:TextBox ID="txtThuTu" runat="server" CssClass="tp-input"
                             TextMode="Number" Text="0" />
            </div>

            <div class="form-group">
                <asp:CheckBox ID="chkHienMenu" runat="server" Checked="true"
                              Text=" Hiện trong menu chân trang" /><br />
                <asp:CheckBox ID="chkKichHoat" runat="server" Checked="true"
                              Text=" Kích hoạt" />
            </div>
        </div>

        <div class="form-actions">
            <asp:Button ID="btnLuu" runat="server" data-mot-lan="" CssClass="tp-btn tp-btn-primary"
                        Text="Lưu" ValidationGroup="vgTrang" OnClick="btnLuu_Click" />
        </div>
    </div>

</asp:Content>
