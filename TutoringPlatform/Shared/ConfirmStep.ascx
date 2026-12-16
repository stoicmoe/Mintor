<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="ConfirmStep.ascx.cs" Inherits="Mintor.Shared.ConfirmStep" %>
<%-- Before an action that cannot be undone, show what will happen, then Confirm or Go back.
     On a page:  ucConfirm.Ask("Cancel this booking?", "Cancel booking", sessionId, "effect 1", "effect 2");
     then do the real work in the page's OnConfirmed handler, reading ucConfirm.Argument. --%>
<asp:Panel ID="pnl" runat="server" CssClass="confirm" Visible="false">
    <div class="confirm-title"><asp:Literal ID="litTitle" runat="server" Mode="Encode" /></div>
    <asp:Repeater ID="rptEffects" runat="server">
        <HeaderTemplate><ul class="effects"></HeaderTemplate>
        <ItemTemplate><li><%#: Container.DataItem %></li></ItemTemplate>
        <FooterTemplate></ul></FooterTemplate>
    </asp:Repeater>
    <div class="actions">
        <asp:Button ID="btnConfirm" runat="server" CssClass="button" CausesValidation="false" OnClick="btnConfirm_Click" />
        <asp:Button ID="btnBack" runat="server" Text="Go back" CssClass="button plain" CausesValidation="false" OnClick="btnBack_Click" />
    </div>
</asp:Panel>
