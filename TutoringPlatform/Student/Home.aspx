<%@ Page Title="Student home" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Home.aspx.cs" Inherits="Mintor.Student.Home" %>
<%@ MasterType VirtualPath="~/Site.Master" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <h1>Welcome back, <asp:Label ID="lblName" runat="server" /></h1>
    <div class="cards">
        <div class="card stat">
            <span class="muted">Available wallet balance</span>
            <asp:Label ID="lblBalance" runat="server" CssClass="big" />
            <asp:HyperLink runat="server" NavigateUrl="~/Student/Wallet.aspx" Text="Open my wallet →" />
        </div>
        <div class="card stat">
            <span class="muted">Next session</span>
            <asp:Label ID="lblNext" runat="server" CssClass="next" />
            <asp:HyperLink runat="server" NavigateUrl="~/Student/UpcomingSessions.aspx" Text="All upcoming sessions →" />
        </div>
    </div>
    <h2>Shortcuts</h2>
    <div class="tiles"><%= SiteMenu.TilesHtml(this) %></div>
</asp:Content>
