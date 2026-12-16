<%@ Page Title="Teaching courses" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="TeachingCourses.aspx.cs" Inherits="Mintor.Tutor.TeachingCourses" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>My teaching courses</h1>
    <p class="lead">Pass the assessment, ask to teach, then wait for a Support Agent to approve. The last column is your next step.</p>
    <p id="pVerify" runat="server" class="banner wait">You are not verified yet, and a request is approved only for verified tutors (or peer tutors who completed the course). <a href="MyDocuments.aspx">Upload your certification</a></p>
    <asp:Repeater ID="rptCourses" runat="server" OnItemCommand="rptCourses_ItemCommand">
        <HeaderTemplate><table><tr><th>Course</th><th>Assessment</th><th>Request</th><th class="num">Hourly rate</th><th>Next step</th></tr></HeaderTemplate>
        <ItemTemplate><tr>
            <td><%#: Eval("course_name") %><br /><small><%#: Eval("subject_category") %>, <%#: Eval("language") %></small></td>
            <td><span class="<%#: Fmt.Badge(Eval("assessment_result")) %>"><%#: Eval("assessment_result") == DBNull.Value ? "Not taken" : Eval("assessment_result") + " (" + Eval("assessment_score") + ")" %></span></td>
            <td><span class="<%#: Fmt.Badge(Eval("approval_status")) %>"><%#: Eval("approval_status") == DBNull.Value ? "None" : Eval("approval_status") %></span></td>
            <td class="num"><%#: Fmt.Money(Eval("hourly_rate")) %></td>
            <td>
                <p><%#: NextStep((System.Data.DataRowView)Container.DataItem) %></p>
                <asp:Panel runat="server" CssClass="inline" Visible='<%# !"Pass".Equals(Eval("assessment_result")) %>'>
                    <asp:TextBox ID="txtScore" runat="server" TextMode="Number" min="0" max="100" placeholder="Score 0-100" aria-label="Score" />
                    <asp:Button runat="server" Text="Record assessment" CssClass="button small" CommandName="Assess" CommandArgument='<%# Eval("course_id") %>' />
                </asp:Panel>
                <asp:Panel runat="server" CssClass="inline" Visible='<%# CanRequest((System.Data.DataRowView)Container.DataItem) || "Approved".Equals(Eval("approval_status")) %>'>
                    <asp:TextBox ID="txtRate" runat="server" TextMode="Number" step="0.01" min="0.01" max="500" placeholder="Hourly rate" aria-label="Hourly rate" />
                    <asp:Button runat="server" CssClass="button small" CommandArgument='<%# Eval("course_id") %>'
                        Text='<%# "Approved".Equals(Eval("approval_status")) ? "Change rate" : "Ask to teach" %>'
                        CommandName='<%# "Approved".Equals(Eval("approval_status")) ? "Rate" : "Request" %>' />
                </asp:Panel>
            </td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</asp:Content>
