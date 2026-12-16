<%@ Page Title="Raise a dispute" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="RaiseDispute.aspx.cs" Inherits="Mintor.Shared.RaiseDispute" %>
<%@ Register Src="~/Shared/DocumentUpload.ascx" TagPrefix="uc" TagName="DocumentUpload" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Raise a dispute</h1>
    <asp:Panel ID="pnlNothing" runat="server" Visible="false" CssClass="card">
        <p>You have no past session and no payment yet, so there is nothing to dispute.</p>
    </asp:Panel>
    <asp:Panel ID="pnlForm" runat="server" CssClass="card">
        <label>What is it about?
            <asp:DropDownList ID="ddlCategory" runat="server">
                <asp:ListItem Value="">Choose a category</asp:ListItem>
                <asp:ListItem Value="Quality">Quality of the session</asp:ListItem>
                <asp:ListItem Value="Conduct">Conduct of a person</asp:ListItem>
                <asp:ListItem Value="Payment">A payment</asp:ListItem>
            </asp:DropDownList>
        </label>
        <label>Session <asp:DropDownList ID="ddlSession" runat="server" /></label>
        <label>Payment <asp:DropDownList ID="ddlPayment" runat="server" /></label>
        <p class="hint">Choose a session, a payment or both. A payment dispute always needs the payment.</p>
        <label>What happened? <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" ValidateRequestMode="Disabled" Rows="5" MaxLength="500" /></label>
        <fieldset><legend>Evidence (optional, you can add more later)</legend><uc:DocumentUpload ID="ucUpload" runat="server" /></fieldset>
        <p class="actions">
            <asp:Button ID="btnRaise" runat="server" Text="Raise dispute" CssClass="button" OnClick="btnRaise_Click" />
            <a class="button plain" href="MyDisputes.aspx">Go back</a>
        </p>
    </asp:Panel>
</asp:Content>
