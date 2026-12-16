<%@ Page Title="Tutor" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="TutorPage.aspx.cs" Inherits="Mintor.Student.TutorPage" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <p><a href="FindTutor.aspx">Back to the search</a></p>
    <div class="title"><h1><asp:Literal ID="litName" runat="server" Mode="Encode" /></h1><asp:Label ID="lblStatus" runat="server" /></div>
    <p class="lead"><asp:Literal ID="litProfile" runat="server" Mode="Encode" /></p>
    <div class="card">
        <h2><asp:Literal ID="litRating" runat="server" Mode="Encode" /></h2>
        <asp:Repeater ID="rptStars" runat="server"><ItemTemplate>
            <div class="stars"><span><%#: Eval("Stars") %></span><div class="bar wide"><i style="width:<%#: Eval("Percent") %>%"></i></div><span class="num"><%#: Eval("Reviews") %></span></div>
        </ItemTemplate></asp:Repeater>
    </div>
    <h2>Upcoming sessions</h2>
    <p id="pEmpty" runat="server" class="empty">This tutor has no upcoming session.</p>
    <asp:Repeater ID="rptSessions" runat="server">
        <HeaderTemplate><table><tr><th>When</th><th>Course</th><th>Type</th><th class="num">Seats left</th><th class="num">Price</th><th></th></tr></HeaderTemplate>
        <ItemTemplate><tr>
            <td><%#: Fmt.When(Eval("scheduled_start_time")) %><br /><small><%#: Eval("duration") %> minutes</small></td>
            <td><%#: Eval("course_name") %></td><td><%#: Eval("session_type") %></td>
            <td class="num"><%#: Eval("seats_left") %> of <%#: Eval("max_capacity") %></td><td class="num"><%#: Fmt.Money(Eval("price")) %></td>
            <td><a class="button small" runat="server" visible='<%# WhyNot((System.Data.DataRowView)Container.DataItem) == "" %>' href='<%# "BookSession.aspx?session=" + Eval("session_id") %>'>Book</a><%#: WhyNot((System.Data.DataRowView)Container.DataItem) %></td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</asp:Content>
