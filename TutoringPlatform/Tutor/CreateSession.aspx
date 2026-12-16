<%@ Page Title="Create a session" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CreateSession.aspx.cs" Inherits="Mintor.Tutor.CreateSession" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Create a session</h1>
    <asp:Panel ID="pnlMissing" runat="server" Visible="false" CssClass="card">
        <p><asp:Literal ID="litMissing" runat="server" Mode="Encode" /></p>
        <p class="actions"><asp:HyperLink ID="lnkMissing" runat="server" CssClass="button" /></p>
    </asp:Panel>
    <asp:Panel ID="pnlForm" runat="server" CssClass="card">
        <label>Course <asp:DropDownList ID="ddlCourse" runat="server" /></label>
        <div class="row">
            <label>Availability slot <asp:DropDownList ID="ddlSlot" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlSlot_Changed" /></label>
            <label>Date <asp:DropDownList ID="ddlDate" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlDate_Changed" /></label>
        </div>
        <p class="hint"><asp:Literal ID="litDay" runat="server" Mode="Encode" /></p>
        <div class="row">
            <label>Start time <asp:DropDownList ID="ddlStart" runat="server" /></label>
            <label>Duration in minutes (30 to 180) <asp:TextBox ID="txtDuration" runat="server" TextMode="Number" min="30" max="180" Text="60" /></label>
        </div>
        <div class="row">
            <label>Type
                <asp:DropDownList ID="ddlType" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlType_Changed">
                    <asp:ListItem>Group</asp:ListItem>
                    <asp:ListItem>One-on-One</asp:ListItem>
                </asp:DropDownList>
            </label>
            <label id="lblCapacity" runat="server">Seats (2 to 20) <asp:TextBox ID="txtCapacity" runat="server" TextMode="Number" min="2" max="20" Text="5" /></label>
        </div>
        <p class="actions"><asp:Button ID="btnCreate" runat="server" Text="Create session" CssClass="button" OnClick="btnCreate_Click" /></p>
    </asp:Panel>
</asp:Content>
