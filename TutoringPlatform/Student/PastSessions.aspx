<%@ Page Title="Past sessions" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="PastSessions.aspx.cs" Inherits="Mintor.Student.PastSessions" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>My past sessions</h1>
    <p id="pWaiting" runat="server" class="banner wait"><asp:Literal ID="litWaiting" runat="server" Mode="Encode" /></p>
    <p id="pEmpty" runat="server" class="empty">You have no past session yet.</p>
    <asp:Repeater ID="rptSessions" runat="server">
        <HeaderTemplate><table><tr><th>When</th><th>Course</th><th>Tutor</th><th>Session</th><th>My attendance</th><th>My review</th><th></th></tr></HeaderTemplate>
        <ItemTemplate><tr class="<%#: (bool)Eval("waiting_for_review") ? "flag" : "" %>">
            <td><%#: Fmt.When(Eval("scheduled_start_time")) %><br /><small><%#: Eval("duration") %> minutes</small></td>
            <td><%#: Eval("course_name") %></td><td><%#: Eval("tutor_name") %></td>
            <td><span class="<%#: Fmt.Badge(Eval("session_status")) %>"><%#: "Scheduled".Equals(Eval("session_status")) ? "Not completed yet" : Eval("session_status") %></span></td>
            <td><%#: Fmt.Text(Eval("attendance_status")) %></td>
            <td><%#: (bool)Eval("waiting_for_review") ? "Waiting for your review" : Eval("rating") == DBNull.Value ? "-" : Fmt.Count((int)Eval("rating"), "star", "stars") %></td>
            <td><a class="button small" runat="server" visible='<%# Eval("can_review") %>' href='<%# "SessionFeedback.aspx?session=" + Eval("session_id") %>'><%#: (bool)Eval("waiting_for_review") ? "Review" : "Open" %></a></td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</asp:Content>
