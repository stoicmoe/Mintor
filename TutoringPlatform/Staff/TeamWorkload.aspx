<%@ Page Title="Team workload" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="TeamWorkload.aspx.cs" Inherits="Mintor.Staff.TeamWorkload" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Team workload</h1>
    <div class="card row">
        <label>Overloaded from this many unresolved disputes <asp:TextBox ID="txtLoad" runat="server" TextMode="Number" min="1" max="999" Text="3" /></label>
        <label>Waiting too long from this many days <asp:TextBox ID="txtDays" runat="server" TextMode="Number" min="1" max="999" Text="7" /></label>
        <asp:Button ID="btnApply" runat="server" Text="Apply" CssClass="button" OnClick="btnApply_Click" />
    </div>
    <h2>Who is overloaded?</h2>
    <p><asp:Literal ID="litLoad" runat="server" Mode="Encode" /></p>
    <asp:Repeater ID="rptStaff" runat="server">
        <HeaderTemplate><table><tr><th>Name</th><th>Role</th><th class="num">Open</th><th class="num">Escalated</th><th class="num">Unresolved</th><th class="num">Resolved</th><th></th></tr></HeaderTemplate>
        <ItemTemplate><tr class="<%#: IsOverloaded(Eval("unresolved")) ? "flag" : "" %>">
            <td><%#: Eval("staff_name") %></td><td><%#: Eval("role") %></td>
            <td class="num"><%#: Eval("open_disputes") %></td><td class="num"><%#: Eval("escalated_disputes") %></td>
            <td class="num"><strong><%#: Eval("unresolved") %></strong></td><td class="num"><%#: Eval("resolved_disputes") %></td>
            <td><%#: IsOverloaded(Eval("unresolved")) ? "Overloaded" : "" %></td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
    <h2>Which disputes have waited too long?</h2>
    <p><asp:Literal ID="litWait" runat="server" Mode="Encode" /></p>
    <asp:Repeater ID="rptDisputes" runat="server">
        <HeaderTemplate><table><tr><th class="num">Days open</th><th>Raised on</th><th>Raised by</th><th>Category</th><th>Status</th><th>With</th><th></th></tr></HeaderTemplate>
        <ItemTemplate><tr class="<%#: IsLate(Eval("days_open")) ? "flag" : "" %>">
            <td class="num"><strong><%#: Eval("days_open") %></strong></td><td><%#: Fmt.Day(Eval("submission_date")) %></td>
            <td><%#: Eval("raised_by") %></td><td><%#: Eval("category") %></td>
            <td><span class="<%#: Fmt.Badge(Eval("status")) %>"><%#: Eval("status") %></span></td>
            <td><%#: Fmt.Text(Eval("handler_name")) %></td><td><%#: IsLate(Eval("days_open")) ? "Too long" : "" %></td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</asp:Content>
