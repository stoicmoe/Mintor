<%@ Page Title="My performance" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Performance.aspx.cs" Inherits="Mintor.Tutor.Performance" %>
<%@ MasterType VirtualPath="~/Site.Master" %>
<%@ Register Src="~/Shared/RatingSummary.ascx" TagPrefix="uc" TagName="RatingSummary" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <h1>My performance</h1>

    <h2>Earnings</h2>
    <div class="form inline">
        <label>From</label>
        <asp:TextBox ID="txtFrom" runat="server" TextMode="Date" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFrom" CssClass="val" Display="Dynamic" ErrorMessage="Pick a start date." />
        <label>To</label>
        <asp:TextBox ID="txtTo" runat="server" TextMode="Date" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTo" CssClass="val" Display="Dynamic" ErrorMessage="Pick an end date." />
        <asp:Button ID="btnShow" runat="server" Text="Show" CssClass="button" OnClick="btnShow_Click" />
    </div>
    <asp:Label ID="lblPeriod" runat="server" CssClass="muted" />
    <div class="cards">
        <div class="card stat"><div class="muted">Completed sessions</div><asp:Label ID="lblSessions" runat="server" CssClass="big" /></div>
        <div class="card stat"><div class="muted">Gross</div><asp:Label ID="lblGross" runat="server" CssClass="big" /></div>
        <div class="card stat"><div class="muted">Platform commission (15%)</div><asp:Label ID="lblCommission" runat="server" CssClass="big" /></div>
        <div class="card stat"><div class="muted">Net earnings</div><asp:Label ID="lblNet" runat="server" CssClass="big" /></div>
    </div>

    <h2>Rating</h2>
    <uc:RatingSummary ID="rating" runat="server" />
</asp:Content>
