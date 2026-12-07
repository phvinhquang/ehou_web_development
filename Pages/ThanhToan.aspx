<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ThanhToan.aspx.cs"
    Inherits="WebApp.Pages.ThanhToan" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Đặt hàng</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <asp:Panel ID="pnlBuoc" runat="server" CssClass="buoc">
        <span class="xong">1. Giỏ hàng</span>
        <span class="dang">2. Thông tin giao hàng</span>
        <span>3. Hoàn tất</span>
    </asp:Panel>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <%-- ---------------- Da dat hang xong ---------------- --%>
    <asp:Panel ID="pnlXong" runat="server" Visible="false">
        <div class="tp-card" style="max-width:640px; margin:0 auto; text-align:center;">
            <h1>Đã nhận đơn hàng</h1>
            <p>Mã tra cứu đơn hàng của bạn là</p>
            <p style="font-size:1.75rem; font-weight:800; letter-spacing:1px;
                      color:var(--cam-dam); font-family:Consolas, monospace;">
                <asp:Literal ID="ltMaDon" runat="server" /></p>
            <p class="help">Hãy lưu lại mã này. Bạn có thể tra cứu tình trạng đơn
               bất cứ lúc nào mà không cần đăng nhập.</p>
            <div class="form-actions" style="justify-content:center;">
                <asp:HyperLink ID="lnkTraCuu" runat="server" CssClass="tp-btn tp-btn-primary">
                    Tra cứu đơn này</asp:HyperLink>
                <a class="tp-btn" href="<%= ResolveUrl("~/Pages/DanhSachSanPham.aspx") %>">
                    Tiếp tục mua hàng</a>
            </div>
        </div>
    </asp:Panel>

    <%-- ---------------- Bieu mau dat hang ---------------- --%>
    <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnDatHang">
        <asp:ValidationSummary ID="vsDat" runat="server" CssClass="tp-alert tp-alert-error"
                               ValidationGroup="vgDat" DisplayMode="BulletList"
                               HeaderText="Vui lòng kiểm tra lại:" />

        <div class="gio-layout">

            <div class="tp-card" style="margin:0;">
                <div class="card-head"><h2>Thông tin giao hàng</h2></div>

                <div class="form-grid">
                    <div class="form-group">
                        <asp:Label runat="server" AssociatedControlID="txtHoTen"
                                   CssClass="lbl" Text="Họ tên người nhận *" />
                        <asp:TextBox ID="txtHoTen" runat="server" CssClass="tp-input"
                                     MaxLength="100" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtHoTen"
                            ValidationGroup="vgDat" Display="None"
                            ErrorMessage="Vui lòng nhập họ tên người nhận." />
                    </div>

                    <div class="form-group">
                        <asp:Label runat="server" AssociatedControlID="txtDienThoai"
                                   CssClass="lbl" Text="Số điện thoại *" />
                        <asp:TextBox ID="txtDienThoai" runat="server" CssClass="tp-input"
                                     MaxLength="20" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDienThoai"
                            ValidationGroup="vgDat" Display="None"
                            ErrorMessage="Vui lòng nhập số điện thoại." />
                    </div>

                    <div class="form-group rong">
                        <asp:Label runat="server" AssociatedControlID="txtEmail"
                                   CssClass="lbl" Text="Email" />
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="tp-input"
                                     TextMode="Email" MaxLength="100" />
                        <span class="help">Không bắt buộc. Dùng để gửi xác nhận đơn hàng.</span>
                    </div>

                    <div class="form-group rong">
                        <asp:Label runat="server" AssociatedControlID="txtDiaChi"
                                   CssClass="lbl" Text="Địa chỉ giao hàng *" />
                        <asp:TextBox ID="txtDiaChi" runat="server" CssClass="tp-input"
                                     MaxLength="250" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDiaChi"
                            ValidationGroup="vgDat" Display="None"
                            ErrorMessage="Vui lòng nhập địa chỉ giao hàng." />
                    </div>

                    <div class="form-group rong">
                        <asp:Label runat="server" AssociatedControlID="txtGhiChu"
                                   CssClass="lbl" Text="Ghi chú" />
                        <asp:TextBox ID="txtGhiChu" runat="server" CssClass="tp-input"
                                     TextMode="MultiLine" MaxLength="500" />
                        <span class="help">Yêu cầu về thời gian giao, nơi nhận hàng...</span>
                    </div>
                </div>

                <asp:Panel ID="pnlChuaDangNhap" runat="server" CssClass="tp-alert tp-alert-info">
                    Bạn đang đặt hàng mà không đăng nhập. Đơn vẫn được ghi nhận và
                    tra cứu được bằng mã đơn.
                    <a href="<%= ResolveUrl("~/Login.aspx") %>">Đăng nhập</a>
                    để đơn hàng gắn vào tài khoản.
                </asp:Panel>
            </div>

            <div>
                <div class="tp-card" style="margin-bottom:14px;">
                    <div class="card-head"><h2>Đơn hàng</h2></div>
                    <asp:Repeater ID="rptGio" runat="server">
                        <ItemTemplate>
                            <div class="tong-dong" style="align-items:flex-start;">
                                <span>
                                    <%# Server.HtmlEncode(Eval("TenSanPham").ToString()) %>
                                    <br /><span class="help">
                                        <%# Eval("SoLuong") %> × <%# HienThi.Tien(Eval("GiaBan")) %></span>
                                </span>
                                <span><strong><%# HienThi.Tien(Eval("ThanhTien")) %></strong></span>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <div class="tong-tien">
                    <div class="tong-dong tong">
                        <span>Tổng tiền</span>
                        <span><asp:Literal ID="ltTongTien" runat="server" /></span>
                    </div>
                    <asp:Button ID="btnDatHang" runat="server" data-mot-lan="" CssClass="tp-btn tp-btn-primary"
                                Text="Đặt hàng" ValidationGroup="vgDat"
                                Style="width:100%; margin-top:14px;"
                                OnClick="btnDatHang_Click" />
                    <a class="tp-btn" style="width:100%; margin-top:8px; text-align:center;"
                       href="<%= ResolveUrl("~/Pages/GioHang.aspx") %>">Về giỏ hàng</a>
                </div>
            </div>

        </div>
    </asp:Panel>

</asp:Content>
