<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="QLDonHang.aspx.cs"
    Inherits="WebApp.Admin.QLDonHang" MasterPageFile="~/MasterPages/Admin.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Đơn hàng</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Đơn hàng</h1>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <%-- ---------------- Cac con so tong quan ---------------- --%>
    <div class="kpi-grid">
        <div class="kpi canh"><b><asp:Literal ID="ltChoXacNhan" runat="server" /></b>
            <span>Chờ xác nhận</span></div>
        <div class="kpi"><b><asp:Literal ID="ltDangGiao" runat="server" /></b>
            <span>Đang giao</span></div>
        <div class="kpi tot"><b><asp:Literal ID="ltDaGiao" runat="server" /></b>
            <span>Đã giao</span></div>
        <div class="kpi nguy"><b><asp:Literal ID="ltDaHuy" runat="server" /></b>
            <span>Đã hủy</span></div>
    </div>

    <div class="filter-bar">
        <div class="form-group">
            <asp:Label runat="server" AssociatedControlID="ddlTrangThai"
                       CssClass="lbl" Text="Trạng thái" />
            <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="tp-input"
                              AutoPostBack="true"
                              OnSelectedIndexChanged="ddlLoc_SelectedIndexChanged">
                <asp:ListItem Value="" Text="Tất cả" />
                <asp:ListItem Value="1" Text="Chờ xác nhận" />
                <asp:ListItem Value="2" Text="Đã xác nhận" />
                <asp:ListItem Value="3" Text="Đang giao" />
                <asp:ListItem Value="4" Text="Đã giao" />
                <asp:ListItem Value="5" Text="Đã hủy" />
            </asp:DropDownList>
        </div>
        <div class="form-group">
            <asp:Label runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="lbl" Text="Mã đơn / tên / điện thoại" />
            <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="tp-input"
                         MaxLength="100" />
        </div>
        <div class="form-group">
            <asp:Label runat="server" AssociatedControlID="txtTuNgay"
                       CssClass="lbl" Text="Từ ngày" />
            <asp:TextBox ID="txtTuNgay" runat="server" CssClass="tp-input"
                         TextMode="Date" />
        </div>
        <div class="form-group">
            <asp:Label runat="server" AssociatedControlID="txtDenNgay"
                       CssClass="lbl" Text="Đến ngày" />
            <asp:TextBox ID="txtDenNgay" runat="server" CssClass="tp-input"
                         TextMode="Date" />
        </div>
        <div class="form-group">
            <asp:Button ID="btnLoc" runat="server" CssClass="tp-btn tp-btn-steel"
                        Text="Áp dụng" OnClick="btnLoc_Click" />
        </div>
    </div>

    <div class="tp-card">
        <div class="table-scroll">
            <asp:GridView ID="gvDon" runat="server" AutoGenerateColumns="false"
                          CssClass="grid" GridLines="None" UseAccessibleHeader="true"
                          DataKeyNames="MaDonHang" OnRowCommand="gvDon_RowCommand">
                <Columns>
                    <asp:TemplateField HeaderText="Mã đơn">
                        <ItemTemplate>
                            <span style="font-family:Consolas, monospace;">
                                <%# Server.HtmlEncode(Eval("MaDonHienThi").ToString()) %></span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="NgayDat" HeaderText="Ngày đặt"
                                    DataFormatString="{0:dd/MM/yyyy HH:mm}" />
                    <asp:BoundField DataField="HoTen" HeaderText="Người nhận" />
                    <asp:BoundField DataField="DienThoai" HeaderText="Điện thoại" />
                    <asp:TemplateField HeaderText="Mặt hàng">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# Eval("SoMatHang") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Tổng tiền">
                        <ItemStyle CssClass="so" />
                        <ItemTemplate><strong><%# HienThi.Tien(Eval("TongTien")) %></strong></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Trạng thái">
                        <ItemTemplate><%# HienThi.NhanTrangThaiDon(Eval("TrangThai")) %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate>
                            <asp:LinkButton ID="lbXem" runat="server" CssClass="tp-btn tp-btn-small"
                                            Text="Xem" CommandName="Xem"
                                            CommandArgument='<%# Eval("MaDonHang") %>' />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

        <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
            Không có đơn hàng nào phù hợp.
        </asp:Panel>

        <asp:Panel ID="pnlPager" runat="server" Visible="false" CssClass="pager">
            <asp:LinkButton ID="lbPrev" runat="server" CssClass="tp-btn tp-btn-small"
                            Text="← Trang trước" OnClick="lbPrev_Click" />
            <span><asp:Literal ID="ltTrang" runat="server" /></span>
            <asp:LinkButton ID="lbNext" runat="server" CssClass="tp-btn tp-btn-small"
                            Text="Trang sau →" OnClick="lbNext_Click" />
        </asp:Panel>
    </div>

</asp:Content>
