<%@ Page Title="My learning" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MyLearning.aspx.cs" Inherits="Mintor.Student.MyLearning" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>My learning</h1>
    <p id="pEmpty" runat="server" class="empty">You are not enrolled in a course yet. <a href="Courses.aspx">Browse the catalog</a></p>
    <asp:Repeater ID="rptCourses" runat="server"><ItemTemplate>
        <div class="card">
            <div class="title"><h2><%#: Eval("course_name") %></h2><span class="<%#: Fmt.Badge(Eval("enrollment_status")) %>"><%#: Eval("enrollment_status") %></span></div>
            <div class="bar wide" role="img" aria-label="<%#: Fmt.Number(Eval("progress_percentage")) %> percent"><i style="width:<%#: Fmt.Number(Eval("progress_percentage")) %>%"></i></div>
            <dl>
                <dt>Progress</dt><dd><%#: Fmt.Number(Eval("progress_percentage")) %>%</dd>
                <dt>Sessions attended</dt><dd><%#: Eval("sessions_attended") %></dd>
                <dt>Hours learned</dt><dd><%#: Fmt.Number(Eval("hours_learned")) %></dd>
                <dt>Enrolled since</dt><dd><%#: Fmt.Day(Eval("enrollment_date")) %></dd>
                <dt>Estimated finish</dt><dd><strong><%#: Finish((System.Data.DataRowView)Container.DataItem) %></strong></dd>
            </dl>
        </div>
    </ItemTemplate></asp:Repeater>
    <p id="pHow" runat="server" class="hint">The estimate assumes you keep your average pace since you enrolled. For example, 40% in 100 days means the other 60% takes about 150 more days.</p>
</asp:Content>
