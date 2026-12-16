<%@ Page Title="Staff home" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Home.aspx.cs" Inherits="Mintor.Staff.Home" %>
<%@ MasterType VirtualPath="~/Site.Master" %>
<%@ Register Src="~/Staff/Dashboard.ascx" TagPrefix="uc" TagName="Dashboard" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <h1>Welcome back, <asp:Label ID="lblName" runat="server" /></h1>
    <div class="cards">
        <div class="card stat">
            <span class="muted">Your role</span>
            <asp:Label ID="lblRole" runat="server" CssClass="badge" />
        </div>
        <asp:Panel ID="pnlLead" runat="server" CssClass="card stat" Visible="false">
            <span class="muted">Your Team Lead</span>
            <asp:Label ID="lblLead" runat="server" CssClass="next" />
        </asp:Panel>
    </div>
    <h2>Platform today</h2>
    <uc:Dashboard ID="ucDashboard" runat="server" />
    <h2>Shortcuts</h2>
    <div class="tiles"><%= SiteMenu.TilesHtml(this) %></div>
</asp:Content>
