<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Default.aspx.cs"
    Inherits="WebApp._Default" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Tân Phát – Thiết bị công nghiệp và tự động hóa</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="alert alert-error">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <%-- ---------------- Khoi dau trang ---------------- --%>
    <section class="hero">
        <div class="hero-main">
            <span class="kicker">Từ năm 2008</span>
            <h1>Thiết bị điện và hệ thống tự động hóa cho nhà máy</h1>
            <p>Tân Phát sản xuất tủ điện, máy biến áp và tích hợp hệ thống điều
               khiển. Một nhà cung cấp làm được cả phần thiết bị lẫn phần điều
               khiển giúp nhà máy tiết kiệm chi phí phối hợp.</p>
            <a class="btn btn-primary" href="<%= ResolveUrl("~/Pages/DanhSachSanPham.aspx") %>">Xem sản phẩm</a>
            <a class="btn btn-ghost" href="<%= ResolveUrl("~/Pages/TrangTinh.aspx?trang=gioi-thieu") %>">Giới thiệu công ty</a>
        </div>
        <div class="hero-side">
            <div class="hero-stat"><b>180+</b><span>nhân sự, trong đó 45 kỹ sư</span></div>
            <div class="hero-stat"><b>12.000 m²</b><span>nhà máy tại Hưng Yên</span></div>
            <div class="hero-stat"><b>600+</b><span>khách hàng doanh nghiệp</span></div>
        </div>
    </section>

    <%-- ---------------- Linh vuc hoat dong ---------------- --%>
    <div class="section-head">
        <h2>Lĩnh vực hoạt động</h2>
    </div>

    <asp:Repeater ID="rptLinhVuc" runat="server">
        <HeaderTemplate><div class="linhvuc-grid"></HeaderTemplate>
        <ItemTemplate>
            <a class="linhvuc-card"
               href='<%# ResolveUrl("~/Pages/ChiTietLinhVuc.aspx?lv=") + Eval("DuongDan") %>'>
                <h3><%# Server.HtmlEncode(Eval("TenLinhVuc").ToString()) %></h3>
                <p><%# Server.HtmlEncode(Eval("MoTaNgan").ToString()) %></p>
                <span class="dem"><%# Eval("SoSanPham") %> sản phẩm / dịch vụ →</span>
            </a>
        </ItemTemplate>
        <FooterTemplate></div></FooterTemplate>
    </asp:Repeater>

    <%-- ---------------- San pham noi bat ---------------- --%>
    <div class="section-head">
        <h2>Sản phẩm nổi bật</h2>
        <a href="<%= ResolveUrl("~/Pages/DanhSachSanPham.aspx") %>">Xem tất cả →</a>
    </div>

    <asp:Repeater ID="rptSanPham" runat="server">
        <HeaderTemplate><div class="sanpham-grid"></HeaderTemplate>
        <ItemTemplate>
            <article class="sp-card">
                <a class="sp-anh" data-label='<%# Server.HtmlEncode(Eval("TenLoai").ToString()) %>'
                   href='<%# ResolveUrl("~/Pages/ChiTietSanPham.aspx?sp=") + Eval("DuongDan") %>'>
                    <%# TheAnh(Eval("AnhDaiDien"), Eval("TenSanPham")) %>
                </a>
                <div class="sp-than">
                    <span class="sp-loai"><%# Server.HtmlEncode(Eval("TenLoai").ToString()) %></span>
                    <h3><a href='<%# ResolveUrl("~/Pages/ChiTietSanPham.aspx?sp=") + Eval("DuongDan") %>'>
                        <%# Server.HtmlEncode(Eval("TenSanPham").ToString()) %></a></h3>
                    <span class="sp-sku"><%# Server.HtmlEncode(Eval("MaSKU").ToString()) %></span>
                    <div class="sp-gia">
                        <span class="gia"><%# HienThi.Tien(Eval("GiaBan")) %></span>
                        <%# HienThi.GiaGoc(Eval("GiaKhuyenMai"), Eval("DonGia")) %>
                        <div class='<%# HienThi.LopKho(Eval("LaDichVu"), Eval("TonKho")) %>'>
                            <%# HienThi.NhanKho(Eval("LaDichVu"), Eval("TonKho")) %></div>
                    </div>
                </div>
            </article>
        </ItemTemplate>
        <FooterTemplate></div></FooterTemplate>
    </asp:Repeater>

    <%-- ---------------- Tin tuc ---------------- --%>
    <div class="section-head">
        <h2>Tin tức</h2>
        <a href="<%= ResolveUrl("~/Pages/DanhSachTin.aspx") %>">Xem tất cả →</a>
    </div>

    <asp:Repeater ID="rptTin" runat="server">
        <HeaderTemplate><div class="tin-grid"></HeaderTemplate>
        <ItemTemplate>
            <article class="tin-card">
                <a class="tin-anh" data-label='<%# Server.HtmlEncode(Eval("TenChuyenMuc").ToString()) %>'
                   href='<%# ResolveUrl("~/Pages/ChiTietTin.aspx?tin=") + Eval("DuongDan") %>'>
                    <%# TheAnh(Eval("AnhDaiDien"), Eval("TieuDe")) %>
                </a>
                <div class="tin-than">
                    <div class="tin-meta">
                        <span class="cm"><%# Server.HtmlEncode(Eval("TenChuyenMuc").ToString()) %></span>
                        <span><%# Eval("NgayDang", "{0:dd/MM/yyyy}") %></span>
                    </div>
                    <h3><a href='<%# ResolveUrl("~/Pages/ChiTietTin.aspx?tin=") + Eval("DuongDan") %>'>
                        <%# Server.HtmlEncode(Eval("TieuDe").ToString()) %></a></h3>
                    <p><%# Server.HtmlEncode(Eval("TomTat").ToString()) %></p>
                </div>
            </article>
        </ItemTemplate>
        <FooterTemplate></div></FooterTemplate>
    </asp:Repeater>

</asp:Content>
