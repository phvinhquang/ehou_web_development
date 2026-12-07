<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="GioHang.aspx.cs"
    Inherits="WebApp.Pages.GioHang" MasterPageFile="~/MasterPages/Site.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Giỏ hàng</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="buoc">
        <span class="dang">1. Giỏ hàng</span>
        <span>2. Thông tin giao hàng</span>
        <span>3. Hoàn tất</span>
    </div>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        <p>Giỏ hàng đang trống.</p>
        <a class="tp-btn tp-btn-primary" href="<%= ResolveUrl("~/Pages/DanhSachSanPham.aspx") %>">
            Xem sản phẩm</a>
    </asp:Panel>

    <asp:Panel ID="pnlGio" runat="server">
        <div class="gio-layout">

            <div class="tp-card" style="margin:0;">
                <div class="table-scroll">
                    <asp:GridView ID="gvGio" runat="server" AutoGenerateColumns="false"
                                  CssClass="grid" GridLines="None" UseAccessibleHeader="true"
                                  DataKeyNames="MaSanPham"
                                  OnRowCommand="gvGio_RowCommand">
                        <Columns>
                            <asp:TemplateField HeaderText="Sản phẩm">
                                <ItemTemplate>
                                    <a href='<%# ResolveUrl("~/Pages/ChiTietSanPham.aspx?sp=") + Eval("DuongDan") %>'>
                                        <%# Server.HtmlEncode(Eval("TenSanPham").ToString()) %></a>
                                    <div class="sp-sku"><%# Server.HtmlEncode(Eval("MaSKU").ToString()) %></div>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Đơn giá">
                                <ItemStyle CssClass="so" />
                                <ItemTemplate><%# HienThi.Tien(Eval("GiaBan")) %></ItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Số lượng">
                                <ItemStyle CssClass="giua" />
                                <ItemTemplate>
                                    <asp:TextBox ID="txtSoLuong" runat="server" CssClass="tp-input"
                                                 TextMode="Number" Style="width:78px; text-align:center;"
                                                 Text='<%# Eval("SoLuong") %>' />
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Thành tiền">
                                <ItemStyle CssClass="so" />
                                <ItemTemplate>
                                    <strong><%# HienThi.Tien(Eval("ThanhTien")) %></strong>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="">
                                <ItemStyle CssClass="giua" />
                                <ItemTemplate>
                                    <asp:LinkButton ID="lbBo" runat="server" CssClass="tp-btn tp-btn-small tp-btn-danger"
                                                    Text="Bỏ" CommandName="Bo"
                                                    CommandArgument='<%# Eval("MaSanPham") %>'
                                                    OnClientClick="return confirm('Bỏ sản phẩm này khỏi giỏ hàng?');" />
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>

                <div class="form-actions">
                    <asp:Button ID="btnCapNhat" runat="server" data-mot-lan="" CssClass="tp-btn tp-btn-steel"
                                Text="Cập nhật số lượng" OnClick="btnCapNhat_Click" />
                    <asp:Button ID="btnXoaHet" runat="server" data-mot-lan="" CssClass="tp-btn"
                                Text="Xóa toàn bộ giỏ" OnClick="btnXoaHet_Click"
                                OnClientClick="return confirm('Xóa toàn bộ giỏ hàng?');" />
                    <a class="tp-btn" href="<%= ResolveUrl("~/Pages/DanhSachSanPham.aspx") %>">
                        Tiếp tục mua</a>
                </div>
            </div>

            <div class="tong-tien">
                <div class="tong-dong">
                    <span>Số mặt hàng</span>
                    <span><asp:Literal ID="ltSoMatHang" runat="server" /></span>
                </div>
                <div class="tong-dong">
                    <span>Tổng số lượng</span>
                    <span><asp:Literal ID="ltTongSoLuong" runat="server" /></span>
                </div>
                <div class="tong-dong tong">
                    <span>Tổng tiền</span>
                    <span><asp:Literal ID="ltTongTien" runat="server" /></span>
                </div>
                <asp:Button ID="btnThanhToan" runat="server" CssClass="tp-btn tp-btn-primary"
                            Text="Tiến hành đặt hàng" Style="width:100%; margin-top:14px;"
                            OnClick="btnThanhToan_Click" />
                <p class="help" style="margin-top:10px;">
                    Giá trên website là giá tham khảo. Nhân viên sẽ gọi lại xác nhận
                    đơn hàng trước khi giao.</p>
            </div>

        </div>
    </asp:Panel>

</asp:Content>
