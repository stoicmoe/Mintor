<%@ Page Title="Become a tutor" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="PeerTutor.aspx.cs" Inherits="Mintor.Student.PeerTutor" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Become a peer tutor</h1>
    <p class="lead">Finished a course? You can teach it to other students. A Support Agent approves your request after you pass the course assessment in the tutor view.</p>
    <asp:Panel ID="pnlNone" runat="server" CssClass="card" Visible="false">
        <p>You have not completed a course yet. When a tutor sets your progress to 100%, the course shows up here.</p>
        <p class="actions"><a class="button plain" href="MyLearning.aspx">See my learning</a></p>
    </asp:Panel>
    <asp:Panel ID="pnlForm" runat="server" CssClass="card narrow">
        <label>Completed course <asp:DropDownList ID="ddlCourse" runat="server" /></label>
        <label>Your hourly rate (above 0, at most 500.00) <asp:TextBox ID="txtRate" runat="server" TextMode="Number" step="0.01" min="0.01" max="500" placeholder="e.g. 100.00" /></label>
        <p class="actions"><asp:Button ID="btnApply" runat="server" Text="Apply to teach" CssClass="button" OnClick="btnApply_Click" /></p>
    </asp:Panel>
    <h2>My teaching requests</h2>
    <p id="pEmpty" runat="server" class="empty">You have not applied yet.</p>
    <asp:Repeater ID="rptRequests" runat="server">
        <HeaderTemplate><table><tr><th>Course</th><th class="num">Hourly rate</th><th>Assessment</th><th>Status</th></tr></HeaderTemplate>
        <ItemTemplate><tr>
            <td><%#: Eval("course_name") %></td><td class="num"><%#: Fmt.Money(Eval("hourly_rate")) %></td>
            <td><%#: Eval("assessment_result") == DBNull.Value ? "Not taken yet (tutor view, Teaching courses)" : Eval("assessment_result") + " (" + Eval("assessment_score") + ")" %></td>
            <td><span class="<%#: Fmt.Badge(Eval("approval_status")) %>"><%#: Eval("approval_status") %></span></td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</asp:Content>
