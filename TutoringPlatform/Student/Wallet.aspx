<%@ Page Title="My wallet" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Wallet.aspx.cs" Inherits="Mintor.Student.Wallet" %>
<%@ MasterType VirtualPath="~/Site.Master" %>
<%@ Register Src="~/Shared/ConfirmStep.ascx" TagPrefix="uc" TagName="ConfirmStep" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <h1>My wallet</h1>
    <div class="cards">
        <div class="card stat">
            <span class="muted">Available balance</span>
            <asp:Label ID="lblBalance" runat="server" CssClass="big" />
            <asp:Label ID="lblHeldNote" runat="server" CssClass="muted" />
        </div>
        <div class="card">
            <h2>Top up</h2>
            <div class="form">
                <label>Amount (0.01 to 1000.00)</label>
                <asp:TextBox ID="txtAmount" runat="server" placeholder="e.g. 50.00" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtAmount" CssClass="val" Display="Dynamic" ErrorMessage="Enter an amount." />
                <asp:RangeValidator runat="server" ControlToValidate="txtAmount" Type="Currency" MinimumValue="0.01" MaximumValue="1000.00" CssClass="val" Display="Dynamic" ErrorMessage="Enter a number above 0.00 and at most 1000.00, like 50.00." />
                <asp:Button ID="btnReview" runat="server" Text="Review top-up" CssClass="button" OnClick="btnReview_Click" />
            </div>
            <uc:ConfirmStep ID="confirm" runat="server" OnConfirmed="confirm_Confirmed" />
        </div>
    </div>

    <h2>Statement</h2>
    <asp:GridView ID="gvStatement" runat="server" CssClass="grid" AutoGenerateColumns="false" GridLines="None"
                  OnRowDataBound="gvStatement_RowDataBound" EmptyDataText="No transactions yet. Top up to get started.">
        <Columns>
            <asp:BoundField DataField="transaction_date" HeaderText="Date" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
            <asp:BoundField DataField="transaction_type" HeaderText="Type" />
            <asp:TemplateField HeaderText="Amount" ItemStyle-CssClass="num">
                <ItemTemplate><asp:Label ID="lblAmount" runat="server" /></ItemTemplate>
            </asp:TemplateField>
            <asp:TemplateField HeaderText="Status">
                <ItemTemplate><asp:Label ID="lblStatus" runat="server" /></ItemTemplate>
            </asp:TemplateField>
            <asp:BoundField DataField="running_balance" HeaderText="Balance" DataFormatString="{0:0.00}" ItemStyle-CssClass="num" />
        </Columns>
    </asp:GridView>
    <asp:Label ID="lblHeldTotal" runat="server" CssClass="muted" />
</asp:Content>
