<%@ Page Title="My disputes" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MyDisputes.aspx.cs" Inherits="Mintor.Staff.MyDisputes" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>My disputes</h1>
    <p class="lead">Open and escalated disputes assigned to you, oldest first.</p>
    <p id="pEmpty" runat="server" class="empty">No dispute is waiting for you.</p>
    <asp:Repeater ID="rptDisputes" runat="server">
        <HeaderTemplate><table><tr><th>Raised on</th><th>Raised by</th><th>About</th><th>Status</th><th class="num">Days open</th><th></th></tr></HeaderTemplate>
        <ItemTemplate><tr>
            <td><%#: Fmt.Day(Eval("submission_date")) %></td>
            <td><%#: Eval("raised_by") %></td>
            <td><%#: Eval("category") %><br /><small><%#: Eval("course_name") == DBNull.Value ? "No session" : Eval("course_name") + ", " + Fmt.When(Eval("scheduled_start_time")) %></small></td>
            <td><span class="<%#: Fmt.Badge(Eval("status")) %>"><%#: Eval("status") %></span></td>
            <td class="num"><%#: Eval("days_open") %></td>
            <td><a class="button small" href="DisputeDetails.aspx?dispute=<%#: Eval("dispute_id") %>">Open</a></td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</asp:Content>
