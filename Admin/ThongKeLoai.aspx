<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="ThongKeLoai.aspx.cs" Inherits="WebApp.Admin.ThongKeLoai" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Thống kê loại sản phẩm</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <h1>Thống kê loại sản phẩm</h1>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="tp-alert">
        <asp:Literal ID="ltMessage" runat="server" />
    </asp:Panel>

    <div class="tp-card">
        <div class="card-head">
            <h2>Thống kê loại sản phẩm</h2>
        </div>
        <div class="table-scroll">
            <asp:GridView ID="gvThongKeLoaiSanPham" runat="server" AutoGenerateColumns="false"
                CssClass="grid" GridLines="None" UseAccessibleHeader="true">
                <columns>
                    <asp:TemplateField HeaderText="Mã loại">
                        <itemstyle cssclass="giua" />
                        <itemtemplate><%# Eval("MaLoai") %></itemtemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Tên loại">
                        <itemtemplate><%# Eval("TenLoai") %></itemtemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Số lượng">
                        <itemstyle cssclass="so" />
                        <itemtemplate>
                            <strong><%# Eval("SoLuong") %></strong>
                        </itemtemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Đang bán">
                        <itemstyle cssclass="so" />
                        <itemtemplate>
                            <strong><%# Eval("DangBan") %></strong>
                        </itemtemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Tồn kho">
                        <itemstyle cssclass="so" />
                        <itemtemplate>
                            <strong><%# Eval("TonKho") %></strong>
                        </itemtemplate>
                    </asp:TemplateField>
                </columns>
            </asp:GridView>
        </div>
        <asp:Panel ID="pnlThongKeLoaiSanPham" runat="server" Visible="false" CssClass="trong">
            Chưa có dữ liệu loại sản phẩm.
        </asp:Panel>
    </div>

</asp:Content>

