<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ChiTietSanPham.aspx.cs"
    Inherits="WebApp.Pages.ChiTietSanPham" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">
    <asp:Literal ID="ltPageTitle" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="breadcrumb">
        <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
        <a href="<%= ResolveUrl("~/Pages/DanhSachSanPham.aspx") %>"> › Sản phẩm</a>
        <asp:Literal ID="ltBreadcrumb" runat="server" />
    </div>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <asp:Panel ID="pnlSanPham" runat="server">
        <div class="sp-detail">

            <div>
                <div class="sp-detail-anh">
                    <asp:Literal ID="ltAnh" runat="server" Mode="PassThrough" />
                </div>

                <h1 style="margin-top:20px;"><asp:Literal ID="ltTen" runat="server" /></h1>
                <p style="color:var(--xam);"><asp:Literal ID="ltMoTaNgan" runat="server" /></p>

                <%-- ==============================================================
                     MO TA CHI TIET - ket xuat HTML NGUYEN VAN.

                     Day la mot trong nhung cho DUY NHAT trong he thong khong
                     HtmlEncode du lieu truoc khi hien. Bat buoc phai vay: de
                     bai yeu cau gioi thieu san pham co dinh dang - bang thong
                     so, danh sach dac tinh - nen noi dung la HTML; encode thi
                     khach se thay chu "&lt;table&gt;" thay vi bang thong so.

                     An toan cua cho nay KHONG nam o day ma nam o luc GHI: moi
                     noi dung deu di qua HtmlSanitizer.Loc() trong
                     SanPhamBLL.ChuanBi() truoc khi xuong CSDL. Xem chu thich
                     day du trong HtmlSanitizer.cs.
                     ============================================================== --%>
                <div class="noidung-html">
                    <asp:Literal ID="ltNoiDung" runat="server" Mode="PassThrough" />
                </div>
            </div>

            <%-- ---------------- Khoi mua hang ---------------- --%>
            <div class="sp-mua">
                <span class="sp-loai"><asp:Literal ID="ltLoai" runat="server" /></span>
                <div class="gia-lon"><asp:Literal ID="ltGia" runat="server" /></div>
                <asp:Literal ID="ltGiaGoc" runat="server" Mode="PassThrough" />

                <table class="sp-thongso">
                    <tr><th scope="row">Mã SKU</th>
                        <td><asp:Literal ID="ltSKU" runat="server" /></td></tr>
                    <tr><th scope="row">Loại</th>
                        <td><asp:Literal ID="ltLoai2" runat="server" /></td></tr>
                    <asp:PlaceHolder ID="phLinhVuc" runat="server" Visible="false">
                    <tr><th scope="row">Lĩnh vực</th>
                        <td><asp:Literal ID="ltLinhVuc" runat="server" /></td></tr>
                    </asp:PlaceHolder>
                    <tr><th scope="row">Tình trạng</th>
                        <td><asp:Literal ID="ltKho" runat="server" /></td></tr>
                </table>

                <asp:Panel ID="pnlMua" runat="server">
                    <div class="so-luong-box">
                        <asp:Label runat="server" AssociatedControlID="txtSoLuong"
                                   CssClass="lbl" Style="margin:0;" Text="Số lượng" />
                        <asp:TextBox ID="txtSoLuong" runat="server" CssClass="tp-input"
                                     TextMode="Number" Text="1" />
                    </div>
                    <asp:Button ID="btnThemGio" runat="server" data-mot-lan="" CssClass="tp-btn tp-btn-primary"
                                Text="Thêm vào giỏ hàng" OnClick="btnThemGio_Click"
                                Style="width:100%;" />
                    <a class="tp-btn" style="width:100%; margin-top:8px; text-align:center;"
                       href="<%= ResolveUrl("~/Pages/GioHang.aspx") %>">Xem giỏ hàng</a>
                </asp:Panel>

                <asp:Panel ID="pnlHetHang" runat="server" Visible="false"
                           CssClass="tp-alert tp-alert-error" Style="margin:14px 0 0;">
                    Sản phẩm tạm hết hàng. Vui lòng
                    <a href="<%= ResolveUrl("~/Pages/LienHe.aspx") %>">liên hệ</a>
                    để được thông báo khi có hàng.
                </asp:Panel>
            </div>

        </div>

        <%-- ---------------- San pham cung loai ---------------- --%>
        <asp:Panel ID="pnlCungLoai" runat="server" Visible="false">
            <div class="section-head"><h2>Sản phẩm cùng loại</h2></div>
            <asp:Repeater ID="rptCungLoai" runat="server">
                <HeaderTemplate><div class="sanpham-grid"></HeaderTemplate>
                <ItemTemplate>
                    <article class="sp-card">
                        <a class="sp-anh" data-label='<%# Server.HtmlEncode(Eval("TenLoai").ToString()) %>'
                           href='<%# ResolveUrl("~/Pages/ChiTietSanPham.aspx?sp=") + Eval("DuongDan") %>'>
                            <%# TheAnh(Eval("AnhDaiDien"), Eval("TenSanPham")) %>
                        </a>
                        <div class="sp-than">
                            <h3><a href='<%# ResolveUrl("~/Pages/ChiTietSanPham.aspx?sp=") + Eval("DuongDan") %>'>
                                <%# Server.HtmlEncode(Eval("TenSanPham").ToString()) %></a></h3>
                            <div class="sp-gia">
                                <span class="gia"><%# HienThi.Tien(Eval("GiaBan")) %></span>
                            </div>
                        </div>
                    </article>
                </ItemTemplate>
                <FooterTemplate></div></FooterTemplate>
            </asp:Repeater>
        </asp:Panel>
    </asp:Panel>

</asp:Content>
