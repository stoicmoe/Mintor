<%@ Page Title="Courses" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Courses.aspx.cs" Inherits="Mintor.Student.Courses" %>
<%@ Register Src="~/Shared/ConfirmStep.ascx" TagPrefix="uc" TagName="ConfirmStep" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Course catalog</h1>
    <uc:ConfirmStep ID="ucConfirm" runat="server" OnConfirmed="ucConfirm_Confirmed" OnCancelled="ucConfirm_Cancelled" />
    <asp:Panel ID="pnlCatalog" runat="server">
        <div class="card row">
            <label>Subject <asp:DropDownList ID="ddlSubject" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlSubject_Changed" /></label>
        </div>
        <asp:Repeater ID="rptCourses" runat="server" OnItemCommand="rptCourses_ItemCommand">
            <HeaderTemplate><table><tr><th>Course</th><th>Subject</th><th>Language</th><th class="num">Tutors</th><th class="num">Students</th><th>My status</th><th></th></tr></HeaderTemplate>
            <ItemTemplate><tr>
                <td><%#: Eval("course_name") %></td><td><%#: Eval("subject_category") %></td><td><%#: Eval("language") %></td>
                <td class="num"><%#: Eval("approved_tutors") %></td><td class="num"><%#: Eval("active_enrollments") %></td>
                <td><span runat="server" visible='<%# Eval("enrollment_status") != DBNull.Value %>' class='<%# Fmt.Badge(Eval("enrollment_status")) %>'><%#: "Active".Equals(Eval("enrollment_status")) ? "Enrolled" : Eval("enrollment_status") %></span></td>
                <td>
                    <asp:Button runat="server" CssClass="button small" CommandName="Enroll" CommandArgument='<%# Eval("course_id") %>'
                        Text='<%# "Withdrawn".Equals(Eval("enrollment_status")) ? "Enroll again" : "Enroll" %>'
                        Visible='<%# Eval("enrollment_status") == DBNull.Value || "Withdrawn".Equals(Eval("enrollment_status")) %>' />
                    <asp:Button runat="server" CssClass="button small plain" CommandName="Withdraw" CommandArgument='<%# Eval("course_id") %>' Text="Withdraw"
                        Visible='<%# "Active".Equals(Eval("enrollment_status")) %>' />
                </td>
            </tr></ItemTemplate>
            <FooterTemplate></table></FooterTemplate>
        </asp:Repeater>
    </asp:Panel>
</asp:Content>
