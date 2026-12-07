<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Default.aspx.cs"
    Inherits="WebApp._Default" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Tân Phát – Thiết bị công nghiệp và tự động hóa</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert tp-alert-error">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <%-- ---------------- Khoi dau trang ---------------- --%>
    <section class="hero" aria-labelledby="hero-title">
        <div class="hero-main">
            <span class="kicker">Sản xuất · Tích hợp · Dịch vụ kỹ thuật</span>
            <h1 id="hero-title">Thiết bị điện công nghiệp và giải pháp tự động hóa</h1>
            <p>Tủ điện, máy biến áp và hệ thống điều khiển cho nhà máy — từ thiết kế, chế tạo đến hỗ trợ kỹ thuật.</p>
            <div class="hero-actions">
                <a class="tp-btn tp-btn-primary" href="<%= ResolveUrl("~/Pages/DanhSachSanPham.aspx") %>">Khám phá sản phẩm</a>
                <a class="tp-btn tp-btn-ghost" href="<%= ResolveUrl("~/Pages/LienHe.aspx") %>">Yêu cầu tư vấn</a>
            </div>
        </div>
        <div class="hero-image">
            <img src="<%= ResolveUrl("~/Static/images/tu-dien-phan-phoi.jpg") %>" alt="Tủ điện công nghiệp được lắp đặt trong nhà máy" fetchpriority="high" />
        </div>
    </section>

    <section class="company-stats" aria-label="Thông tin doanh nghiệp">
        <div><strong>Từ 2008</strong><span>Hoạt động trong lĩnh vực</span></div>
        <div><strong>180+</strong><span>Nhân sự, gồm 45 kỹ sư</span></div>
        <div><strong>12.000 m²</strong><span>Nhà máy tại Hưng Yên</span></div>
        <div><strong>600+</strong><span>Khách hàng doanh nghiệp</span></div>
    </section>

    <%-- ---------------- Linh vuc hoat dong ---------------- --%>
    <div class="section-head sh-nhan">
        <h2>Lĩnh vực hoạt động</h2>
    </div>

    <asp:Repeater ID="rptLinhVuc" runat="server">
        <HeaderTemplate><div class="linhvuc-grid"></HeaderTemplate>
        <ItemTemplate>
            <a class="linhvuc-card"
               href='<%# ResolveUrl("~/Pages/ChiTietLinhVuc.aspx?lv=") + Eval("DuongDan") %>'>
                <span class="linhvuc-image"><%# TheAnh(Eval("AnhDaiDien"), Eval("TenLinhVuc")) %></span>
                <span class="linhvuc-content">
                    <strong><%# Server.HtmlEncode(Eval("TenLinhVuc").ToString()) %></strong>
                    <span><%# Server.HtmlEncode(Eval("MoTaNgan").ToString()) %></span>
                    <span class="dem">Xem lĩnh vực <span aria-hidden="true">→</span></span>
                </span>
            </a>
        </ItemTemplate>
        <FooterTemplate></div></FooterTemplate>
    </asp:Repeater>

    <%-- ---------------- San pham noi bat ---------------- --%>
    <div class="section-head sh-nut">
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
    <div class="section-head sh-dong">
        <h2>Tin tức</h2>
        <a href="<%= ResolveUrl("~/Pages/DanhSachTin.aspx") %>">Xem tất cả →</a>
    </div>

    <asp:Repeater ID="rptTin" runat="server">
        <HeaderTemplate><div class="tin-grid tin-dong"></HeaderTemplate>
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
