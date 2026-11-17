<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="QLLoaiSanPham.aspx.cs"
    Inherits="WebApp.Admin.QLLoaiSanPham" MasterPageFile="~/MasterPages/Admin.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Loại sản phẩm</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Loại sản phẩm</h1>
    <p class="help" style="margin-bottom:18px;">
        Cây hai cấp. Số sản phẩm của loại cha được tính đệ quy, tính cả sản phẩm
        của các loại con.</p>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <div class="gio-layout">

        <div class="card" style="margin:0;">
            <div class="card-head"><h2>Danh sách</h2></div>
            <div class="table-scroll">
                <asp:GridView ID="gvLoai" runat="server" AutoGenerateColumns="false"
                              CssClass="grid" GridLines="None" UseAccessibleHeader="true"
                              DataKeyNames="MaLoai"
                              OnRowDataBound="gvLoai_RowDataBound"
                              OnRowCommand="gvLoai_RowCommand">
                    <Columns>
                        <asp:TemplateField HeaderText="Tên loại">
                            <ItemTemplate>
                                <asp:Literal ID="ltTen" runat="server" />
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="TenLoaiCha" HeaderText="Thuộc loại" />
                        <asp:BoundField DataField="DuongDan" HeaderText="Đường dẫn" />
                        <asp:TemplateField HeaderText="Sản phẩm">
                            <ItemStyle CssClass="giua" />
                            <ItemTemplate><%# Eval("SoSanPham") %></ItemTemplate>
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
                                <asp:LinkButton ID="lbSua" runat="server" CssClass="btn btn-nho"
                                                Text="Sửa" CommandName="Sua"
                                                CommandArgument='<%# Eval("MaLoai") %>' />
                                <asp:LinkButton ID="lbXoa" runat="server" CssClass="btn btn-nho btn-nguy"
                                                Text="Xóa" CommandName="Xoa"
                                                CommandArgument='<%# Eval("MaLoai") %>'
                                                OnClientClick="return confirm('Xóa loại sản phẩm này?');" />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>

        <div class="card" style="margin:0;">
            <div class="card-head">
                <h2><asp:Literal ID="ltTieuDeForm" runat="server" Text="Thêm loại" /></h2>
            </div>

            <asp:ValidationSummary ID="vsLoai" runat="server" CssClass="alert alert-error"
                                   ValidationGroup="vgLoai" DisplayMode="BulletList"
                                   HeaderText="Vui lòng kiểm tra lại:" />

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtTen"
                           CssClass="lbl" Text="Tên loại *" />
                <asp:TextBox ID="txtTen" runat="server" CssClass="form-control"
                             MaxLength="150" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTen"
                    ValidationGroup="vgLoai" Display="None"
                    ErrorMessage="Vui lòng nhập tên loại." />
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="ddlCha"
                           CssClass="lbl" Text="Thuộc loại cha" />
                <asp:DropDownList ID="ddlCha" runat="server" CssClass="form-control" />
                <span class="help">Bỏ trống để tạo loại gốc. Chỉ cho phép hai cấp.</span>
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtDuongDan"
                           CssClass="lbl" Text="Đường dẫn" />
                <asp:TextBox ID="txtDuongDan" runat="server" CssClass="form-control"
                             MaxLength="180" />
                <span class="help">Bỏ trống thì tự sinh từ tên loại.</span>
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtMoTa"
                           CssClass="lbl" Text="Mô tả" />
                <asp:TextBox ID="txtMoTa" runat="server" CssClass="form-control"
                             TextMode="MultiLine" MaxLength="400" />
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtThuTu"
                           CssClass="lbl" Text="Thứ tự" />
                <asp:TextBox ID="txtThuTu" runat="server" CssClass="form-control"
                             TextMode="Number" Text="0" />
            </div>

            <div class="form-group">
                <asp:CheckBox ID="chkKichHoat" runat="server" Checked="true"
                              Text=" Kích hoạt" />
            </div>

            <div class="form-actions">
                <asp:Button ID="btnLuu" runat="server" CssClass="btn btn-primary"
                            Text="Lưu" ValidationGroup="vgLoai" OnClick="btnLuu_Click" />
                <asp:Button ID="btnBoQua" runat="server" CssClass="btn"
                            Text="Thêm mới" CausesValidation="false"
                            OnClick="btnBoQua_Click" />
            </div>
        </div>

    </div>

</asp:Content>
