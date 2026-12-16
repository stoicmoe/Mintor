<%@ Page Title="Tutors and courses" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="TutorsAndCourses.aspx.cs" Inherits="Mintor.Staff.TutorsAndCourses" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Tutors and courses</h1>
    <h2>Who are the best tutors?</h2>
    <p class="hint">Average rating, from tutors with at least 3 reviews.</p>
    <p id="pNoTutors" runat="server" class="empty">No tutor has 3 reviews yet.</p>
    <asp:Repeater ID="rptTutors" runat="server">
        <HeaderTemplate><table><tr><th>Tutor</th><th class="num">Rating</th><th class="num">Reviews</th><th class="num">Completed sessions</th><th class="num">Approved courses</th><th class="num">Years of experience</th><th>Status</th></tr></HeaderTemplate>
        <ItemTemplate><tr>
            <td><%#: (Container.ItemIndex + 1) + ". " + Eval("tutor_name") %></td><td class="num"><strong><%#: Fmt.Money(Eval("avg_rating")) %></strong></td>
            <td class="num"><%#: Eval("reviews_count") %></td><td class="num"><%#: Eval("completed_sessions") %></td><td class="num"><%#: Eval("approved_courses") %></td>
            <td class="num"><%#: Eval("years_of_experience") %></td><td><span class="<%#: Fmt.Badge(Eval("verification_status")) %>"><%#: Eval("verification_status") %></span></td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
    <h2>Which courses have many students but few tutors?</h2>
    <p><asp:Literal ID="litCourses" runat="server" Mode="Encode" /></p>
    <asp:Repeater ID="rptCourses" runat="server">
        <HeaderTemplate><table><tr><th>Course</th><th>Subject</th><th class="num">Active students</th><th class="num">Approved tutors</th><th class="num">Students per tutor</th><th></th></tr></HeaderTemplate>
        <ItemTemplate><tr class="<%#: (int)Eval("needs_tutors") == 1 ? "flag" : "" %>">
            <td><%#: Eval("course_name") %> <small><%#: Eval("language") %></small></td><td><%#: Eval("subject_category") %></td>
            <td class="num"><%#: Eval("active_enrollments") %></td><td class="num"><%#: Eval("approved_tutors") %></td>
            <td class="num"><%#: Fmt.Number(Eval("students_per_tutor")) %></td><td><%#: (int)Eval("needs_tutors") == 1 ? "Needs tutors" : "" %></td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</asp:Content>
