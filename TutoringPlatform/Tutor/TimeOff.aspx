<%@ Page Title="Time off" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="TimeOff.aspx.cs" Inherits="Mintor.Tutor.TimeOff" %>
<%@ Register Src="~/Shared/ConfirmStep.ascx" TagPrefix="uc" TagName="ConfirmStep" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Time off</h1>
    <p class="lead">If you have no session in the period, your time off is approved at once. Otherwise a Team Lead decides, and your sessions go to substitutes.</p>
    <uc:ConfirmStep ID="ucConfirm" runat="server" OnConfirmed="ucConfirm_Confirmed" OnCancelled="ucConfirm_Cancelled" />
    <asp:Panel ID="pnlForm" runat="server" CssClass="card">
        <div class="row">
            <label>From <asp:TextBox ID="txtFrom" runat="server" TextMode="Date" /></label>
            <label>To <asp:TextBox ID="txtTo" runat="server" TextMode="Date" /></label>
        </div>
        <label>Reason (optional) <asp:TextBox ID="txtReason" runat="server" MaxLength="255" /></label>
        <p class="actions"><asp:Button ID="btnPreview" runat="server" Text="Check my sessions, then ask" CssClass="button" OnClick="btnPreview_Click" /></p>
    </asp:Panel>
    <h2>My requests</h2>
    <p id="pEmpty" runat="server" class="empty">You have not asked for time off yet.</p>
    <asp:Repeater ID="rptRequests" runat="server">
        <HeaderTemplate><table><tr><th>From</th><th>To</th><th>Reason</th><th>Status</th><th>Decided by</th></tr></HeaderTemplate>
        <ItemTemplate><tr>
            <td><%#: Fmt.Day(Eval("start_date")) %></td><td><%#: Fmt.Day(Eval("end_date")) %></td><td><%#: Fmt.Text(Eval("reason")) %></td>
            <td><span class="<%#: Fmt.Badge(Eval("approval_status")) %>"><%#: Eval("approval_status") %></span></td>
            <td><%#: Eval("team_lead_name") == DBNull.Value ? ("Approved".Equals(Eval("approval_status")) ? "Automatic, no sessions" : "-") : Eval("team_lead_name") %></td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</asp:Content>
