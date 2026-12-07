<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="QLSanPham.aspx.cs"
    Inherits="WebApp.Admin.QLSanPham" MasterPageFile="~/MasterPages/Admin.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Sản phẩm</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="card-head" style="margin:0 0 18px; border:1px solid var(--vien);
                                  border-radius:var(--goc);">
        <h1>Sản phẩm và dịch vụ</h1>
        <a class="tp-btn tp-btn-primary" href="<%= ResolveUrl("~/Admin/ThemSanPham.aspx") %>">
            + Thêm sản phẩm</a>
    </div>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <div class="filter-bar">
        <div class="form-group">
            <asp:Label runat="server" AssociatedControlID="ddlLoai"
                       CssClass="lbl" Text="Loại" />
            <asp:DropDownList ID="ddlLoai" runat="server" CssClass="tp-input"
                              AutoPostBack="true"
                              OnSelectedIndexChanged="ddlLoc_SelectedIndexChanged" />
        </div>
        <div class="form-group">
            <asp:Label runat="server" AssociatedControlID="ddlTrangThai"
                       CssClass="lbl" Text="Trạng thái" />
            <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="tp-input"
                              AutoPostBack="true"
                              OnSelectedIndexChanged="ddlLoc_SelectedIndexChanged">
                <asp:ListItem Value="" Text="Tất cả" />
                <asp:ListItem Value="1" Text="Ẩn" />
                <asp:ListItem Value="2" Text="Đang bán" />
                <asp:ListItem Value="3" Text="Ngừng bán" />
            </asp:DropDownList>
        </div>
        <div class="form-group">
            <asp:Label runat="server" AssociatedControlID="ddlNhom"
                       CssClass="lbl" Text="Nhóm" />
            <asp:DropDownList ID="ddlNhom" runat="server" CssClass="tp-input"
                              AutoPostBack="true"
                              OnSelectedIndexChanged="ddlLoc_SelectedIndexChanged">
                <asp:ListItem Value="" Text="Tất cả" />
                <asp:ListItem Value="0" Text="Hàng hóa" />
                <asp:ListItem Value="1" Text="Dịch vụ" />
            </asp:DropDownList>
        </div>
        <div class="form-group">
            <asp:Label runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="lbl" Text="Tên / SKU" />
            <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="tp-input"
                         MaxLength="200" />
        </div>
        <div class="form-group">
            <asp:Button ID="btnLoc" runat="server" CssClass="tp-btn tp-btn-steel"
                        Text="Áp dụng" OnClick="btnLoc_Click" />
        </div>
    </div>

    <asp:Panel ID="pnlBulk" runat="server" Visible="false" CssClass="bulk-bar">
        <span><strong><asp:Literal ID="ltSoChon" runat="server" /></strong> sản phẩm được chọn</span>
        <asp:Button ID="btnBatNoiBat" runat="server" data-mot-lan="" CssClass="tp-btn tp-btn-small tp-btn-primary"
                    Text="Đánh dấu nổi bật" OnClick="btnBatNoiBat_Click" />
        <asp:Button ID="btnTatNoiBat" runat="server" data-mot-lan="" CssClass="tp-btn tp-btn-small"
                    Text="Bỏ nổi bật" OnClick="btnTatNoiBat_Click" />
    </asp:Panel>

    <div class="tp-card">
        <div class="table-scroll">
            <asp:GridView ID="gvSanPham" runat="server" AutoGenerateColumns="false"
                          CssClass="grid" GridLines="None" UseAccessibleHeader="true"
                          DataKeyNames="MaSanPham" AllowSorting="true"
                          OnSorting="gvSanPham_Sorting"
                          OnRowCommand="gvSanPham_RowCommand">
                <Columns>
                    <asp:TemplateField>
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate>
                            <asp:CheckBox ID="chkChon" runat="server" />
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Sản phẩm" SortExpression="TenSanPham">
                        <ItemTemplate>
                            <strong><%# Server.HtmlEncode(Eval("TenSanPham").ToString()) %></strong>
                            <div class="sp-sku"><%# Server.HtmlEncode(Eval("MaSKU").ToString()) %></div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="TenLoai" HeaderText="Loại"
                                    SortExpression="TenLoai" />
                    <asp:TemplateField HeaderText="Giá bán" SortExpression="DonGia">
                        <ItemStyle CssClass="so" />
                        <ItemTemplate><%# HienThi.Tien(Eval("GiaBan")) %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Tồn kho" SortExpression="TonKho">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# HienKho(Eval("LaDichVu"), Eval("TonKho")) %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Nổi bật">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# Convert.ToBoolean(Eval("NoiBat")) ? "★" : "" %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Trạng thái">
                        <ItemTemplate><%# HienThi.NhanTrangThaiSanPham(Eval("TrangThai")) %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate>
                            <asp:HyperLink runat="server" CssClass="tp-btn tp-btn-small"
                                NavigateUrl='<%# "~/Admin/ThemSanPham.aspx?ma=" + Eval("MaSanPham") %>'>
                                Sửa</asp:HyperLink>
                            <asp:LinkButton ID="lbXoa" runat="server" CssClass="tp-btn tp-btn-small tp-btn-danger"
                                            Text="Xóa" CommandName="Xoa"
                                            CommandArgument='<%# Eval("MaSanPham") %>'
                                            OnClientClick="return confirm('Xóa sản phẩm này? Sản phẩm đã có trong đơn hàng sẽ chỉ được chuyển sang Ngừng bán.');" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

        <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
            Không có sản phẩm nào phù hợp.
        </asp:Panel>

        <asp:Panel ID="pnlPager" runat="server" Visible="false" CssClass="pager">
            <asp:LinkButton ID="lbPrev" runat="server" CssClass="tp-btn tp-btn-small"
                            Text="← Trang trước" OnClick="lbPrev_Click" />
            <span><asp:Literal ID="ltTrang" runat="server" /></span>
            <asp:LinkButton ID="lbNext" runat="server" CssClass="tp-btn tp-btn-small"
                            Text="Trang sau →" OnClick="lbNext_Click" />
            <asp:Button ID="btnChon" runat="server" CssClass="tp-btn tp-btn-small"
                        Text="Cập nhật ô đã chọn" OnClick="btnChon_Click" />
        </asp:Panel>
    </div>

</asp:Content>
