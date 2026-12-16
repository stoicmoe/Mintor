<%@ Page Title="Book a seat" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="BookSession.aspx.cs" Inherits="Mintor.Student.BookSession" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <p><asp:HyperLink ID="lnkBack" runat="server" Text="Back to the tutor" /></p>
    <h1>Book a seat</h1>
    <div class="card narrow">
        <h2><asp:Literal ID="litCourse" runat="server" Mode="Encode" /></h2>
        <p><asp:Literal ID="litDetails" runat="server" Mode="Encode" /></p>
        <table class="sum">
            <tr><td>My balance now</td><td class="num"><asp:Literal ID="litBalance" runat="server" Mode="Encode" /></td></tr>
            <tr><td>Price of the seat</td><td class="num"><asp:Literal ID="litPrice" runat="server" Mode="Encode" /></td></tr>
            <tr class="total"><td>My balance after booking</td><td class="num"><asp:Literal ID="litAfter" runat="server" Mode="Encode" /></td></tr>
        </table>
        <p class="hint">The price is held from your wallet until the session is completed. You can cancel and get it back up to 24 hours before the session starts.</p>
        <p id="pShort" runat="server" class="banner bad" visible="false"><asp:Literal ID="litShort" runat="server" Mode="Encode" /> <a href="Wallet.aspx">Open my wallet</a></p>
        <p class="actions"><asp:Button ID="btnBook" runat="server" Text="Confirm booking" CssClass="button" OnClick="btnBook_Click" /></p>
    </div>
</asp:Content>
