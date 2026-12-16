<%@ Page Title="My schedule" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MySchedule.aspx.cs" Inherits="Mintor.Tutor.MySchedule" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <div class="title"><h1>My schedule</h1><a class="button" href="CreateSession.aspx">Create a session</a></div>
    <asp:Panel ID="pnlActions" runat="server" CssClass="card alarm">
        <h2>Needs your action</h2>
        <asp:Repeater ID="rptActions" runat="server">
            <HeaderTemplate><table></HeaderTemplate>
            <ItemTemplate><tr>
                <td><%#: Eval("course_name") %><br /><small><%#: Fmt.When(Eval("scheduled_start_time")) %></small></td>
                <td><%#: ActionText((System.Data.DataRowView)Container.DataItem) %></td>
                <td><a class="button small" href="RunSession.aspx?session=<%#: Eval("session_id") %>"><%#: "Complete".Equals(Eval("needed_action")) ? "Complete" : "Mark attendance" %></a></td>
            </tr></ItemTemplate>
            <FooterTemplate></table></FooterTemplate>
        </asp:Repeater>
    </asp:Panel>
    <div class="card row">
        <label>From <asp:TextBox ID="txtFrom" runat="server" TextMode="Date" /></label>
        <label>To <asp:TextBox ID="txtTo" runat="server" TextMode="Date" /></label>
        <asp:Button ID="btnShow" runat="server" Text="Show" CssClass="button" OnClick="btnShow_Click" />
    </div>
    <p id="pEmpty" runat="server" class="empty">You deliver no session in this period.</p>
    <asp:Repeater ID="rptSessions" runat="server">
        <HeaderTemplate><table><tr><th>When</th><th>Course</th><th>Type</th><th class="num">Booked</th><th>Status</th><th>Action</th></tr></HeaderTemplate>
        <ItemTemplate><tr>
            <td><%#: Fmt.When(Eval("scheduled_start_time")) %><br /><small><%#: Eval("duration") %> minutes</small></td>
            <td><%#: Eval("course_name") %> <span class="badge" runat="server" visible='<%# Eval("is_covering") %>'>Covering for another tutor</span></td>
            <td><%#: Eval("session_type") %></td><td class="num"><%#: Eval("booked_count") %></td>
            <td><span class="<%#: Fmt.Badge(Eval("status")) %>"><%#: Eval("status") %></span></td>
            <td><%#: ActionText((System.Data.DataRowView)Container.DataItem) %>
                <a class="button small plain" runat="server" visible='<%# IsUpcoming((System.Data.DataRowView)Container.DataItem) %>' href='<%# "CancelSession.aspx?session=" + Eval("session_id") %>'>Cancel or hand over</a>
                <a class="button small plain" runat="server" visible='<%# HasStarted((System.Data.DataRowView)Container.DataItem) %>' href='<%# "RunSession.aspx?session=" + Eval("session_id") %>'>Open</a></td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</asp:Content>
