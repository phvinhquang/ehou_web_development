<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="BaoCaoBanHang.aspx.cs"
    Inherits="WebApp.Admin.BaoCaoBanHang" MasterPageFile="~/MasterPages/Admin.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Báo cáo bán hàng</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Báo cáo bán hàng</h1>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <%-- ---------------- Cac con so tong quan ---------------- --%>
    <div class="kpi-grid">
        <div class="kpi tot"><b><asp:Literal ID="ltDoanhThu" runat="server" /></b>
            <span>Tổng doanh thu (đơn đã giao)</span></div>
        <div class="kpi"><b><asp:Literal ID="ltSanPham" runat="server" /></b>
            <span>Sản phẩm đang bán</span></div>
        <div class="kpi nguy"><b><asp:Literal ID="ltHetHang" runat="server" /></b>
            <span>Mặt hàng hết kho</span></div>
        <div class="kpi canh"><b><asp:Literal ID="ltLienHe" runat="server" /></b>
            <span>Liên hệ chưa xử lý</span></div>
    </div>

    <div class="filter-bar">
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
            <asp:Button ID="btnXem" runat="server" CssClass="tp-btn tp-btn-steel"
                        Text="Xem báo cáo" OnClick="btnXem_Click" />
        </div>
        <div class="form-group">
            <asp:Button ID="btnXuatCsv" runat="server" CssClass="tp-btn tp-btn-primary"
                        Text="Xuất CSV" OnClick="btnXuatCsv_Click" />
        </div>
    </div>

    <p class="help" style="margin-bottom:18px;">
        Doanh thu chỉ tính đơn <strong>đã giao</strong>. Đơn đã hủy và đơn chưa
        giao không được tính: khách chưa nhận hàng thì tiền chưa chắc về.</p>

    <div class="tp-card">
        <div class="card-head"><h2>Doanh thu theo tháng</h2></div>
        <div class="table-scroll">
            <asp:GridView ID="gvThang" runat="server" AutoGenerateColumns="false"
                          CssClass="grid" GridLines="None" UseAccessibleHeader="true">
                <Columns>
                    <asp:TemplateField HeaderText="Kỳ">
                        <ItemTemplate><%# Eval("Thang") %>/<%# Eval("Nam") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Số đơn">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# Eval("SoDon") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Số sản phẩm bán">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# Eval("SoSanPhamBan") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Doanh thu">
                        <ItemStyle CssClass="so" />
                        <ItemTemplate>
                            <strong><%# HienThi.Tien(Eval("DoanhThu")) %></strong>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
        <asp:Panel ID="pnlThangTrong" runat="server" Visible="false" CssClass="trong">
            Chưa có đơn hàng nào đã giao trong khoảng thời gian này.
        </asp:Panel>
    </div>

    <div class="tp-card">
        <div class="card-head"><h2>Sản phẩm bán chạy</h2></div>
        <div class="table-scroll">
            <asp:GridView ID="gvTop" runat="server" AutoGenerateColumns="false"
                          CssClass="grid" GridLines="None" UseAccessibleHeader="true">
                <Columns>
                    <asp:BoundField DataField="TenSanPham" HeaderText="Sản phẩm" />
                    <asp:BoundField DataField="MaSKU" HeaderText="Mã SKU" />
                    <asp:BoundField DataField="TenLoai" HeaderText="Loại" />
                    <asp:TemplateField HeaderText="Số lượng bán">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# Eval("SoLuongBan") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Số đơn">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate><%# Eval("SoDon") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Doanh thu">
                        <ItemStyle CssClass="so" />
                        <ItemTemplate>
                            <strong><%# HienThi.Tien(Eval("DoanhThu")) %></strong>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
        <asp:Panel ID="pnlTopTrong" runat="server" Visible="false" CssClass="trong">
            Chưa có dữ liệu bán hàng trong khoảng thời gian này.
        </asp:Panel>
    </div>

</asp:Content>
