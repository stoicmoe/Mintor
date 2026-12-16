<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Dashboard.ascx.cs" Inherits="Mintor.Staff.Dashboard" %>
<asp:Panel ID="pnlWarnings" runat="server" CssClass="card alarm" role="alert">
    <h2><asp:Literal ID="litWarnings" runat="server" Mode="Encode" /></h2>
    <p>The money recorded for these bookings does not match the session. Check each one.</p>
    <asp:Repeater ID="rptWarnings" runat="server">
        <HeaderTemplate><table><tr><th>Problem</th><th>Student</th><th>Session</th><th>Session status</th><th class="num">Paid</th><th class="num">Refunded</th></tr></HeaderTemplate>
        <ItemTemplate><tr>
            <td><span class="<%#: Fmt.Badge(Eval("issue")) %>"><%#: Eval("issue") %></span><br /><small><%#: Explain(Eval("issue")) %></small></td>
            <td><%#: Eval("student_name") %></td>
            <td><%#: Eval("course_name") %><br /><small><%#: Fmt.When(Eval("scheduled_start_time")) %></small></td>
            <td><%#: Eval("session_status") %></td>
            <td class="num"><%#: Fmt.Money(Eval("payment_amount")) %></td>
            <td class="num"><%#: Fmt.Money(Eval("refunded_amount")) %></td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</asp:Panel>
<asp:Panel ID="pnlHealthy" runat="server" CssClass="banner good">Every booking has consistent payments.</asp:Panel>
<div class="figures">
    <asp:Repeater ID="rptFigures" runat="server"><ItemTemplate>
        <div><strong><%#: Eval("Value") %></strong><span><%#: Eval("Key") %></span></div>
    </ItemTemplate></asp:Repeater>
</div>
