<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="QLLienHe.aspx.cs"
    Inherits="WebApp.Admin.QLLienHe" MasterPageFile="~/MasterPages/Admin.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Liên hệ</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Liên hệ khách hàng</h1>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <div class="filter-bar">
        <div class="form-group">
            <asp:Label runat="server" AssociatedControlID="ddlTrangThai"
                       CssClass="lbl" Text="Trạng thái" />
            <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="tp-input"
                              AutoPostBack="true"
                              OnSelectedIndexChanged="ddlLoc_SelectedIndexChanged">
                <asp:ListItem Value="" Text="Tất cả" />
                <asp:ListItem Value="1" Text="Mới gửi" />
                <asp:ListItem Value="2" Text="Đã trả lời" />
                <asp:ListItem Value="3" Text="Đã đóng" />
            </asp:DropDownList>
        </div>
        <div class="form-group">
            <asp:Label runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="lbl" Text="Tên / email / chủ đề" />
            <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="tp-input"
                         MaxLength="200" />
        </div>
        <div class="form-group">
            <asp:Button ID="btnLoc" runat="server" CssClass="tp-btn tp-btn-steel"
                        Text="Áp dụng" OnClick="btnLoc_Click" />
        </div>
    </div>

    <%-- ---------------- Khoi tra loi ---------------- --%>
    <asp:Panel ID="pnlTraLoi" runat="server" Visible="false" CssClass="tp-card">
        <div class="card-head">
            <h2>Trả lời liên hệ</h2>
            <asp:Button ID="btnDong" runat="server" CssClass="tp-btn tp-btn-small"
                        Text="Đóng" CausesValidation="false" OnClick="btnDong_Click" />
        </div>

        <table class="sp-thongso">
            <tr><th scope="row">Người gửi</th>
                <td><asp:Literal ID="ltHoTen" runat="server" /></td></tr>
            <tr><th scope="row">Email</th>
                <td><asp:Literal ID="ltEmail" runat="server" /></td></tr>
            <tr><th scope="row">Điện thoại</th>
                <td><asp:Literal ID="ltDienThoai" runat="server" /></td></tr>
            <tr><th scope="row">Chủ đề</th>
                <td><asp:Literal ID="ltChuDe" runat="server" /></td></tr>
            <tr><th scope="row">Nội dung</th>
                <td><asp:Literal ID="ltNoiDung" runat="server" /></td></tr>
            <tr><th scope="row">Gửi lúc</th>
                <td><asp:Literal ID="ltNgayGui" runat="server" /></td></tr>
        </table>

        <div class="form-group">
            <asp:Label runat="server" AssociatedControlID="txtPhanHoi"
                       CssClass="lbl" Text="Nội dung phản hồi" />
            <asp:TextBox ID="txtPhanHoi" runat="server" CssClass="tp-input"
                         TextMode="MultiLine" MaxLength="2000"
                         Style="min-height:130px;" />
        </div>

        <div class="form-actions">
            <asp:Button ID="btnLuuPhanHoi" runat="server" data-mot-lan="" CssClass="tp-btn tp-btn-primary"
                        Text="Lưu phản hồi" OnClick="btnLuuPhanHoi_Click" />
            <asp:Button ID="btnDongLienHe" runat="server" data-mot-lan="" CssClass="tp-btn"
                        Text="Đánh dấu đã đóng" OnClick="btnDongLienHe_Click" />
        </div>
    </asp:Panel>

    <div class="tp-card">
        <div class="table-scroll">
            <asp:GridView ID="gvLienHe" runat="server" AutoGenerateColumns="false"
                          CssClass="grid" GridLines="None" UseAccessibleHeader="true"
                          DataKeyNames="MaLienHe" OnRowCommand="gvLienHe_RowCommand">
                <Columns>
                    <asp:BoundField DataField="NgayGui" HeaderText="Gửi lúc"
                                    DataFormatString="{0:dd/MM/yyyy HH:mm}" />
                    <asp:BoundField DataField="HoTen" HeaderText="Người gửi" />
                    <asp:BoundField DataField="Email" HeaderText="Email" />
                    <asp:TemplateField HeaderText="Chủ đề">
                        <ItemTemplate>
                            <%# Server.HtmlEncode(Eval("ChuDe").ToString()) %>
                            <div class="help"><%# RutGon(Eval("NoiDung"), 90) %></div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Trạng thái">
                        <ItemTemplate><%# HienThi.NhanTrangThaiLienHe(Eval("TrangThai")) %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="TenNguoiXuLy" HeaderText="Người xử lý" />
                    <asp:TemplateField HeaderText="">
                        <ItemStyle CssClass="giua" />
                        <ItemTemplate>
                            <asp:LinkButton ID="lbTraLoi" runat="server" CssClass="tp-btn tp-btn-small"
                                            Text="Trả lời" CommandName="TraLoi"
                                            CommandArgument='<%# Eval("MaLienHe") %>' />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

        <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
            Không có liên hệ nào phù hợp.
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
