<%@ Page Title="My students" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MyStudents.aspx.cs" Inherits="Mintor.Tutor.MyStudents" %>
<%@ Register Src="~/Shared/ConfirmStep.ascx" TagPrefix="uc" TagName="ConfirmStep" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>My students</h1>
    <p class="lead">Students who attended a completed session with you. Progress can only go up, and 100 completes the course.</p>
    <uc:ConfirmStep ID="ucConfirm" runat="server" OnConfirmed="ucConfirm_Confirmed" OnCancelled="ucConfirm_Cancelled" />
    <asp:Panel ID="pnlStudents" runat="server">
        <p id="pEmpty" runat="server" class="empty">No student has attended a completed session with you yet.</p>
        <asp:Panel ID="pnlFilter" runat="server" CssClass="card row">
            <label>Course <asp:DropDownList ID="ddlCourse" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlCourse_Changed" /></label>
        </asp:Panel>
        <asp:Repeater ID="rptStudents" runat="server" OnItemCommand="rptStudents_ItemCommand">
            <HeaderTemplate><table><tr><th>Student</th><th>Course</th><th class="num">Sessions with me</th><th>Last session</th><th>Progress</th><th>New progress</th></tr></HeaderTemplate>
            <ItemTemplate><tr>
                <td><%#: Eval("student_name") %></td><td><%#: Eval("course_name") %></td><td class="num"><%#: Eval("sessions_with_me") %></td><td><%#: Fmt.Day(Eval("last_session")) %></td>
                <td><div class="bar"><i style="width:<%#: Fmt.Number(Eval("progress_percentage")) %>%"></i></div> <%#: Fmt.Number(Eval("progress_percentage")) %>%</td>
                <td>
                    <asp:Panel runat="server" CssClass="inline" Visible='<%# "Active".Equals(Eval("enrollment_status")) %>'>
                        <asp:TextBox ID="txtProgress" runat="server" TextMode="Number" step="0.01" min="0" max="100" aria-label="New progress" />
                        <asp:Button runat="server" CssClass="button small" Text="Update" CommandArgument='<%# Eval("student_id") + "|" + Eval("course_id") %>' />
                    </asp:Panel>
                    <span runat="server" visible='<%# !"Active".Equals(Eval("enrollment_status")) %>' class='<%# Fmt.Badge(Eval("enrollment_status")) %>'><%#: Eval("enrollment_status") %></span>
                </td>
            </tr></ItemTemplate>
            <FooterTemplate></table></FooterTemplate>
        </asp:Repeater>
    </asp:Panel>
</asp:Content>
