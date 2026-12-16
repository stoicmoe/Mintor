<%@ Page Title="Course catalog" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CourseCatalog.aspx.cs" Inherits="Mintor.Staff.CourseCatalog" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Course catalog</h1>
    <div class="card">
        <h2>Add a course</h2>
        <div class="row">
            <label>Course name <asp:TextBox ID="txtName" runat="server" MaxLength="100" /></label>
            <label>Subject <asp:TextBox ID="txtSubject" runat="server" MaxLength="50" placeholder="e.g. Mathematics" /></label>
            <label>Language
                <asp:DropDownList ID="ddlLanguage" runat="server">
                    <asp:ListItem>English</asp:ListItem><asp:ListItem>Arabic</asp:ListItem><asp:ListItem>French</asp:ListItem>
                    <asp:ListItem>German</asp:ListItem><asp:ListItem>Spanish</asp:ListItem>
                </asp:DropDownList>
            </label>
        </div>
        <label>Description (optional) <asp:TextBox ID="txtDescription" runat="server" MaxLength="255" /></label>
        <p class="actions"><asp:Button ID="btnAdd" runat="server" Text="Add course" CssClass="button" OnClick="btnAdd_Click" /></p>
    </div>
    <asp:Repeater ID="rptCourses" runat="server">
        <HeaderTemplate><table><tr><th>Course</th><th>Subject</th><th>Language</th><th class="num">Approved tutors</th><th class="num">Active students</th></tr></HeaderTemplate>
        <ItemTemplate><tr>
            <td><%#: Eval("course_name") %></td><td><%#: Eval("subject_category") %></td><td><%#: Eval("language") %></td>
            <td class="num"><%#: Eval("approved_tutors") %></td><td class="num"><%#: Eval("active_enrollments") %></td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</asp:Content>
