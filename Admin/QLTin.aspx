<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="QLTin.aspx.cs"
    Inherits="WebApp.Admin.QLTin" MasterPageFile="~/MasterPages/Admin.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Tin tức</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="card-head" style="margin:0 0 18px; border:1px solid var(--vien);
                                  border-radius:var(--goc);">
        <h1>Tin tức</h1>
        <a class="tp-btn tp-btn-primary" href="<%= ResolveUrl("~/Admin/ThemTin.aspx") %>">
            + Viết bài mới</a>
    </div>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <div class="filter-bar">
        <div class="form-group">
            <asp:Label runat="server" AssociatedControlID="ddlChuyenMuc"
                       CssClass="lbl" Text="Chuyên mục" />
            <asp:DropDownList ID="ddlChuyenMuc" runat="server" CssClass="tp-input"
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
                <asp:ListItem Value="1" Text="Bản nháp" />
                <asp:ListItem Value="2" Text="Đã đăng" />
            </asp:DropDownList>
        </div>
        <div class="form-group">
            <asp:Label runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="lbl" Text="Tiêu đề" />
            <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="tp-input"
                         MaxLength="200" />
        </div>
        <div class="form-group">
            <asp:Button ID="btnLoc" runat="server" CssClass="tp-btn tp-btn-steel"
                        Text="Áp dụng" OnClick="btnLoc_Click" />
        </div>
    </div>

    <div class="tp-card">
        <div class="table-scroll">
            <asp:GridView ID="gvTin" runat="server" AutoGenerateColumns="false"
                          CssClass="grid" GridLines="None" UseAccessibleHeader="true"
                          DataKeyNames="MaTin" OnRowCommand="gvTin_RowCommand">
                <Columns>
                    <asp:TemplateField HeaderText="Tiêu đề">
                        <ItemTemplate>
                            <strong><%# Server.HtmlEncode(Eval("TieuDe").ToString()) %></strong>
                            <div class="help"><%# Server.HtmlEncode(Eval("TomTat").ToString()) %></div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="TenChuyenMuc" HeaderText="Chuyên mục" />
                    <asp:BoundField DataField="TenTacGia" HeaderText="Người viết" />
                    <asp:BoundField DataField="NgayTao" HeaderText="Tạo lúc"
                                    DataFormatString="{0:dd/MM/yyyy}" />
                    <asp:TemplateField HeaderText="Lượt xem">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# Eval("LuotXem") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Trạng thái">
                        <ItemTemplate><%# HienThi.NhanTrangThaiTin(Eval("TrangThai")) %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate>
                            <asp:HyperLink runat="server" CssClass="tp-btn tp-btn-small"
                                NavigateUrl='<%# "~/Admin/ThemTin.aspx?ma=" + Eval("MaTin") %>'>
                                Sửa</asp:HyperLink>
                            <asp:LinkButton ID="lbXoa" runat="server" CssClass="tp-btn tp-btn-small tp-btn-danger"
                                            Text="Xóa" CommandName="Xoa"
                                            CommandArgument='<%# Eval("MaTin") %>'
                                            OnClientClick="return confirm('Xóa bài viết này?');" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

        <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
            Không có bài viết nào phù hợp.
        </asp:Panel>

        <asp:Panel ID="pnlPager" runat="server" Visible="false" CssClass="pager">
            <asp:LinkButton ID="lbPrev" runat="server" CssClass="tp-btn tp-btn-small"
                            Text="← Trang trước" OnClick="lbPrev_Click" />
            <span><asp:Literal ID="ltTrang" runat="server" /></span>
            <asp:LinkButton ID="lbNext" runat="server" CssClass="tp-btn tp-btn-small"
                            Text="Trang sau →" OnClick="lbNext_Click" />
        </asp:Panel>
    </div>

    <%-- ---------------- Chuyen muc tin ---------------- --%>
    <div class="tp-card">
        <div class="card-head">
            <h2>Chuyên mục tin</h2>
            <asp:Button ID="btnThemCM" runat="server" CssClass="tp-btn tp-btn-small"
                        Text="Thêm mới" CausesValidation="false"
                        OnClick="btnThemCM_Click" />
        </div>

        <div class="table-scroll">
            <asp:GridView ID="gvChuyenMuc" runat="server" AutoGenerateColumns="false"
                          CssClass="grid" GridLines="None" UseAccessibleHeader="true"
                          DataKeyNames="MaChuyenMuc"
                          OnRowCommand="gvChuyenMuc_RowCommand">
                <Columns>
                    <asp:BoundField DataField="TenChuyenMuc" HeaderText="Tên chuyên mục" />
                    <asp:BoundField DataField="DuongDan" HeaderText="Đường dẫn" />
                    <asp:TemplateField HeaderText="Bài viết">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# Eval("SoTin") %></ItemTemplate>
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
                            <asp:LinkButton ID="lbSuaCM" runat="server" CssClass="tp-btn tp-btn-small"
                                            Text="Sửa" CommandName="SuaCM"
                                            CommandArgument='<%# Eval("MaChuyenMuc") %>' />
                            <asp:LinkButton ID="lbXoaCM" runat="server" CssClass="tp-btn tp-btn-small tp-btn-danger"
                                            Text="Xóa" CommandName="XoaCM"
                                            CommandArgument='<%# Eval("MaChuyenMuc") %>'
                                            OnClientClick="return confirm('Xóa chuyên mục này?');" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

        <div class="form-grid" style="margin-top:16px;">
            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtTenCM"
                           CssClass="lbl" Text="Tên chuyên mục" />
                <asp:TextBox ID="txtTenCM" runat="server" CssClass="tp-input"
                             MaxLength="150" />
            </div>
            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtDuongDanCM"
                           CssClass="lbl" Text="Đường dẫn" />
                <asp:TextBox ID="txtDuongDanCM" runat="server" CssClass="tp-input"
                             MaxLength="180" />
            </div>
            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtThuTuCM"
                           CssClass="lbl" Text="Thứ tự" />
                <asp:TextBox ID="txtThuTuCM" runat="server" CssClass="tp-input"
                             TextMode="Number" Text="0" />
            </div>
            <div class="form-group">
                <asp:CheckBox ID="chkKichHoatCM" runat="server" Checked="true"
                              Text=" Kích hoạt" />
            </div>
        </div>

        <div class="form-actions">
            <asp:Button ID="btnLuuCM" runat="server" data-mot-lan="" CssClass="tp-btn tp-btn-primary"
                        Text="Lưu chuyên mục" CausesValidation="false"
                        OnClick="btnLuuCM_Click" />
        </div>
    </div>

</asp:Content>
