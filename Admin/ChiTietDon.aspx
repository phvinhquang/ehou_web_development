<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ChiTietDon.aspx.cs"
    Inherits="WebApp.Admin.ChiTietDon" MasterPageFile="~/MasterPages/Admin.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Chi tiết đơn hàng</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="card-head" style="margin:0 0 18px; border:1px solid var(--vien);
                                  border-radius:var(--goc);">
        <h1>Đơn <asp:Literal ID="ltMaDon" runat="server" /></h1>
        <a class="tp-btn tp-btn-small" href="<%= ResolveUrl("~/Admin/QLDonHang.aspx") %>">
            ← Về danh sách</a>
    </div>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <asp:Panel ID="pnlDon" runat="server">
        <div class="gio-layout">

            <div>
                <div class="tp-card">
                    <div class="card-head">
                        <h2>Thông tin đơn</h2>
                        <asp:Literal ID="ltTrangThai" runat="server" Mode="PassThrough" />
                    </div>
                    <table class="sp-thongso">
                        <tr><th scope="row">Ngày đặt</th>
                            <td><asp:Literal ID="ltNgayDat" runat="server" /></td></tr>
                        <tr><th scope="row">Người nhận</th>
                            <td><asp:Literal ID="ltHoTen" runat="server" /></td></tr>
                        <tr><th scope="row">Điện thoại</th>
                            <td><asp:Literal ID="ltDienThoai" runat="server" /></td></tr>
                        <tr><th scope="row">Email</th>
                            <td><asp:Literal ID="ltEmail" runat="server" /></td></tr>
                        <tr><th scope="row">Địa chỉ giao</th>
                            <td><asp:Literal ID="ltDiaChi" runat="server" /></td></tr>
                        <tr><th scope="row">Ghi chú</th>
                            <td><asp:Literal ID="ltGhiChu" runat="server" /></td></tr>
                        <tr><th scope="row">Khách hàng</th>
                            <td><asp:Literal ID="ltKhachHang" runat="server" /></td></tr>
                        <tr><th scope="row">Người xử lý</th>
                            <td><asp:Literal ID="ltNguoiXuLy" runat="server" /></td></tr>
                    </table>

                    <asp:Panel ID="pnlLyDoHuy" runat="server" Visible="false"
                               CssClass="tp-alert tp-alert-error">
                        <strong>Lý do hủy:</strong>
                        <asp:Literal ID="ltLyDoHuy" runat="server" />
                    </asp:Panel>
                </div>

                <div class="tp-card">
                    <div class="card-head"><h2>Sản phẩm trong đơn</h2></div>
                    <div class="table-scroll">
                        <asp:Repeater ID="rptChiTiet" runat="server">
                            <HeaderTemplate>
                                <table class="grid">
                                    <thead><tr>
                                        <th>Sản phẩm</th><th>Mã SKU</th>
                                        <th>Đơn giá</th><th>SL</th><th>Thành tiền</th>
                                    </tr></thead><tbody>
                            </HeaderTemplate>
                            <ItemTemplate>
                                <tr>
                                    <td><%# Server.HtmlEncode(Eval("TenSanPham").ToString()) %></td>
                                    <td class="sp-sku"><%# Server.HtmlEncode(Eval("MaSKU").ToString()) %></td>
                                    <td class="so"><%# HienThi.Tien(Eval("DonGia")) %></td>
                                    <td class="giua"><%# Eval("SoLuong") %></td>
                                    <td class="so"><strong><%# HienThi.Tien(Eval("ThanhTien")) %></strong></td>
                                </tr>
                            </ItemTemplate>
                            <FooterTemplate></tbody></table></FooterTemplate>
                        </asp:Repeater>
                    </div>

                    <div class="tong-dong tong">
                        <span>Tổng tiền</span>
                        <span><asp:Literal ID="ltTongTien" runat="server" /></span>
                    </div>
                    <p class="help">
                        Tính lại từ bảng chi tiết: <asp:Literal ID="ltTienTinhLai" runat="server" />.
                        Hai số phải khớp nhau — lệch nhau là dấu hiệu đơn bị sửa tay.
                    </p>
                </div>
            </div>

            <div>
                <%-- ---------------- Doi trang thai ---------------- --%>
                <asp:Panel ID="pnlThaoTac" runat="server" CssClass="tp-card">
                    <div class="card-head"><h2>Xử lý đơn</h2></div>

                    <p class="help">Đơn chỉ đi được theo đúng quy trình. Các bước
                       không hợp lệ không hiện nút.</p>

                    <asp:Repeater ID="rptNut" runat="server"
                                  OnItemCommand="rptNut_ItemCommand">
                        <ItemTemplate>
                            <asp:LinkButton ID="lbDoi" runat="server"
                                CssClass='<%# Eval("Lop") %>'
                                Text='<%# Eval("Nhan") %>'
                                CommandName="Doi"
                                CommandArgument='<%# Eval("TrangThai") %>'
                                OnClientClick='<%# Eval("Hoi") %>'
                                Style="display:block; width:100%; margin-bottom:8px;
                                       text-align:center;" />
                        </ItemTemplate>
                    </asp:Repeater>

                    <asp:Panel ID="pnlLyDo" runat="server" Visible="false">
                        <div class="form-group" style="margin-top:12px;">
                            <asp:Label runat="server" AssociatedControlID="txtLyDo"
                                       CssClass="lbl" Text="Lý do hủy (bắt buộc khi hủy đơn)" />
                            <asp:TextBox ID="txtLyDo" runat="server" CssClass="tp-input"
                                         TextMode="MultiLine" MaxLength="500"
                                         placeholder="Ví dụ: khách đổi kế hoạch, hết hàng..." />
                        </div>
                    </asp:Panel>
                </asp:Panel>

                <asp:Panel ID="pnlKetThuc" runat="server" Visible="false"
                           CssClass="tp-card">
                    <div class="card-head"><h2>Xử lý đơn</h2></div>
                    <p>Đơn đã kết thúc, không còn thao tác nào.</p>
                </asp:Panel>

                <%-- ---------------- Nhat ky ---------------- --%>
                <div class="tp-card">
                    <div class="card-head"><h2>Nhật ký trạng thái</h2></div>
                    <p class="help">Do trigger <code>trg_DonHang_AfterUpdate</code>
                       tự ghi, không do mã ứng dụng ghi.</p>
                    <asp:Repeater ID="rptLichSu" runat="server">
                        <HeaderTemplate><ul class="timeline"></HeaderTemplate>
                        <ItemTemplate>
                            <li>
                                <%# HienThi.NhanTrangThaiDon(Eval("TrangThaiMoi")) %>
                                <div class="khi">
                                    <%# Eval("ThoiGian", "{0:dd/MM/yyyy HH:mm}") %>
                                    <%# TenNguoi(Eval("TenNguoiThucHien")) %></div>
                            </li>
                        </ItemTemplate>
                        <FooterTemplate></ul></FooterTemplate>
                    </asp:Repeater>
                </div>
            </div>

        </div>
    </asp:Panel>

</asp:Content>
