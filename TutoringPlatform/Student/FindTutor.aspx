<%@ Page Title="Find a tutor" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="FindTutor.aspx.cs" Inherits="Mintor.Student.FindTutor" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Find a tutor</h1>
    <asp:Panel ID="pnlNoCourse" runat="server" Visible="false" CssClass="card">
        <p>You can search for tutors of the courses you are enrolled in, and you are not enrolled in one yet.</p>
        <p class="actions"><a class="button" href="Courses.aspx">Browse the catalog</a></p>
    </asp:Panel>
    <asp:Panel ID="pnlSearch" runat="server">
        <div class="card row">
            <label>Course <asp:DropDownList ID="ddlCourse" runat="server" /></label>
            <label>Highest hourly rate (optional) <asp:TextBox ID="txtMaxRate" runat="server" TextMode="Number" step="0.01" min="0.01" /></label>
            <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="button" OnClick="btnSearch_Click" />
        </div>
        <p id="pEmpty" runat="server" class="empty" visible="false">No tutor matches. Raise the highest rate or leave it empty.</p>
        <asp:Repeater ID="rptTutors" runat="server">
            <HeaderTemplate><table><tr><th>Tutor</th><th class="num">Rating</th><th class="num">Reviews</th><th class="num">Hourly rate</th><th>Next session with a free seat</th><th></th></tr></HeaderTemplate>
            <ItemTemplate><tr>
                <td><%#: Eval("tutor_name") %> <span class="badge" runat="server" visible='<%# Eval("is_peer_tutor") %>'>Peer tutor</span></td>
                <td class="num"><%#: Fmt.Money(Eval("avg_rating")) %></td><td class="num"><%#: Eval("reviews_count") %></td><td class="num"><%#: Fmt.Money(Eval("hourly_rate")) %></td>
                <td><%#: Eval("next_session_start") == DBNull.Value ? "None planned" : Fmt.When(Eval("next_session_start")) %></td>
                <td><a class="button small" href="TutorPage.aspx?tutor=<%#: Eval("tutor_id") %>">Open</a></td>
            </tr></ItemTemplate>
            <FooterTemplate></table></FooterTemplate>
        </asp:Repeater>
    </asp:Panel>
</asp:Content>
