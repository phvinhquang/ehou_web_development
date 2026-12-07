<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="DanhSachSanPham.aspx.cs"
    Inherits="WebApp.Pages.DanhSachSanPham" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">
    <asp:Literal ID="ltPageTitle" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="breadcrumb">
        <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
        <asp:Literal ID="ltBreadcrumb" runat="server" />
    </div>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <div class="ds-layout">

        <%-- ---------------- Danh muc ben canh ---------------- --%>
        <aside>
            <nav class="side-nav" aria-label="Loại sản phẩm">
                <h4>Loại sản phẩm</h4>
                <asp:HyperLink ID="lnkTatCa" runat="server"
                               NavigateUrl="~/Pages/DanhSachSanPham.aspx">
                    <span>Tất cả</span></asp:HyperLink>
                <asp:Repeater ID="rptLoai" runat="server">
                    <ItemTemplate>
                        <a class='<%# LopLoai(Eval("Cap"), Eval("MaLoai")) %>'
                           href='<%# ResolveUrl("~/Pages/DanhSachSanPham.aspx?loai=") + Eval("DuongDan") %>'>
                            <span><%# Server.HtmlEncode(Eval("TenLoai").ToString()) %></span>
                            <span class="dem"><%# Eval("SoSanPham") %></span>
                        </a>
                    </ItemTemplate>
                </asp:Repeater>
            </nav>
        </aside>

        <%-- ---------------- Danh sach ---------------- --%>
        <div>
            <div class="card-head" style="margin:0 0 16px; border-radius:var(--goc);
                                          border:1px solid var(--vien);">
                <h1><asp:Literal ID="ltTieuDe" runat="server" /></h1>
                <span style="color:var(--xam); font-size:.8125rem;">
                    <asp:Literal ID="ltDemKetQua" runat="server" /></span>
            </div>

            <div class="filter-bar">
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtTuKhoa"
                               CssClass="lbl" Text="Từ khóa" />
                    <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="tp-input"
                                 MaxLength="200" />
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="ddlNhom"
                               CssClass="lbl" Text="Nhóm" />
                    <asp:DropDownList ID="ddlNhom" runat="server" CssClass="tp-input">
                        <asp:ListItem Value="" Text="Hàng hóa và dịch vụ" />
                        <asp:ListItem Value="0" Text="Chỉ hàng hóa" />
                        <asp:ListItem Value="1" Text="Chỉ dịch vụ" />
                    </asp:DropDownList>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="ddlSap"
                               CssClass="lbl" Text="Sắp xếp" />
                    <asp:DropDownList ID="ddlSap" runat="server" CssClass="tp-input">
                        <asp:ListItem Value="Moi" Text="Mới nhất" />
                        <asp:ListItem Value="GiaTang" Text="Giá tăng dần" />
                        <asp:ListItem Value="GiaGiam" Text="Giá giảm dần" />
                        <asp:ListItem Value="TenAZ" Text="Tên A → Z" />
                        <asp:ListItem Value="XemNhieu" Text="Xem nhiều" />
                    </asp:DropDownList>
                </div>
                <div class="form-group">
                    <asp:Button ID="btnLoc" runat="server" CssClass="tp-btn tp-btn-steel"
                                Text="Áp dụng" OnClick="btnLoc_Click" />
                </div>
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

            <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
                Không tìm thấy sản phẩm nào phù hợp.
            </asp:Panel>

            <asp:Panel ID="pnlPager" runat="server" Visible="false" CssClass="pager">
                <asp:LinkButton ID="lbPrev" runat="server" CssClass="tp-btn tp-btn-small"
                                Text="← Trang trước" OnClick="lbPrev_Click" />
                <span><asp:Literal ID="ltTrang" runat="server" /></span>
                <asp:LinkButton ID="lbNext" runat="server" CssClass="tp-btn tp-btn-small"
                                Text="Trang sau →" OnClick="lbNext_Click" />
            </asp:Panel>
        </div>

    </div>

</asp:Content>
