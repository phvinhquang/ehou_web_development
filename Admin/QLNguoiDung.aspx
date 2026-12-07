<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="QLNguoiDung.aspx.cs"
    Inherits="WebApp.Admin.QLNguoiDung" MasterPageFile="~/MasterPages/Admin.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Tài khoản</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Tài khoản</h1>
    <p class="help" style="margin-bottom:18px;">
        Nhân viên xử lý đơn hàng và trả lời liên hệ. Quản trị viên làm được
        thêm danh mục sản phẩm, nội dung giới thiệu, tin tức và báo cáo.</p>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <div class="tp-card">
        <div class="table-scroll">
            <asp:GridView ID="gvUser" runat="server" AutoGenerateColumns="false"
                          CssClass="grid" GridLines="None" UseAccessibleHeader="true"
                          DataKeyNames="UserID" AllowSorting="true"
                          OnSorting="gvUser_Sorting"
                          OnRowCommand="gvUser_RowCommand">
                <Columns>
                    <asp:BoundField DataField="Username" HeaderText="Tài khoản"
                                    SortExpression="Username" />
                    <asp:BoundField DataField="FullName" HeaderText="Họ và tên"
                                    SortExpression="FullName" />
                    <asp:BoundField DataField="Email" HeaderText="Email" />
                    <asp:BoundField DataField="DienThoai" HeaderText="Điện thoại" />
                    <asp:TemplateField HeaderText="Vai trò" SortExpression="Role">
                        <ItemTemplate><%# TenVaiTro(Eval("Role")) %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Đơn hàng">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# Eval("SoDon") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Trạng thái">
                        <ItemTemplate>
                            <%# Convert.ToBoolean(Eval("IsActive"))
                                ? "<span class=\"nhan nhan-xong\">Hoạt động</span>"
                                : "<span class=\"nhan nhan-huy\">Đã khóa</span>" %>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate>
                            <asp:LinkButton ID="lbNhanVien" runat="server"
                                CssClass="tp-btn tp-btn-small" Text="→ Nhân viên"
                                CommandName="LenNhanVien"
                                CommandArgument='<%# Eval("UserID") %>'
                                Visible='<%# LaKhachHang(Eval("Role")) %>' />
                            <asp:LinkButton ID="lbKhachHang" runat="server"
                                CssClass="tp-btn tp-btn-small" Text="→ Khách hàng"
                                CommandName="XuongKhachHang"
                                CommandArgument='<%# Eval("UserID") %>'
                                Visible='<%# LaNhanVien(Eval("Role")) %>' />
                            <asp:LinkButton ID="lbKhoa" runat="server"
                                CssClass="tp-btn tp-btn-small tp-btn-danger"
                                Text='<%# Convert.ToBoolean(Eval("IsActive")) ? "Khóa" : "Mở khóa" %>'
                                CommandName="DoiTrangThai"
                                CommandArgument='<%# Eval("UserID") %>' />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

</asp:Content>
