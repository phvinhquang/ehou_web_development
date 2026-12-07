<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="DanhSachTin.aspx.cs"
    Inherits="WebApp.Pages.DanhSachTin" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">
    <asp:Literal ID="ltPageTitle" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="breadcrumb">
        <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
        <asp:Literal ID="ltBreadcrumb" runat="server" />
    </div>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert tp-alert-error">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <div class="ds-layout">
        <aside>
            <nav class="side-nav" aria-label="Chuyên mục tin">
                <h4>Chuyên mục</h4>
                <a href="<%= ResolveUrl("~/Pages/DanhSachTin.aspx") %>"><span>Tất cả</span></a>
                <asp:Repeater ID="rptChuyenMuc" runat="server">
                    <ItemTemplate>
                        <a href='<%# ResolveUrl("~/Pages/DanhSachTin.aspx?cm=") + Eval("DuongDan") %>'>
                            <span><%# Server.HtmlEncode(Eval("TenChuyenMuc").ToString()) %></span>
                            <span class="dem"><%# Eval("SoTin") %></span>
                        </a>
                    </ItemTemplate>
                </asp:Repeater>
            </nav>
        </aside>

        <div>
            <div class="card-head" style="margin:0 0 16px; border-radius:var(--goc);
                                          border:1px solid var(--vien);">
                <h1><asp:Literal ID="ltTieuDe" runat="server" /></h1>
                <span style="color:var(--xam); font-size:.8125rem;">
                    <asp:Literal ID="ltDem" runat="server" /></span>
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

            <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
                Chưa có bài viết nào trong mục này.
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
