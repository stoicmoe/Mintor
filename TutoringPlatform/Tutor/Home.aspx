<%@ Page Title="Tutor home" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Home.aspx.cs" Inherits="Mintor.Tutor.Home" %>
<%@ MasterType VirtualPath="~/Site.Master" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <h1>Welcome back, <asp:Label ID="lblName" runat="server" /></h1>
    <div class="cards">
        <div class="card stat">
            <span class="muted">Verification status</span>
            <asp:Label ID="lblStatus" runat="server" CssClass="badge" />
            <asp:Label ID="lblStatusHint" runat="server" CssClass="muted" />
        </div>
        <div class="card stat">
            <span class="muted">Experience and default rate</span>
            <asp:Label ID="lblExperience" runat="server" CssClass="next" />
        </div>
    </div>

    <h2>Courses you are approved to teach</h2>
    <asp:GridView ID="gvCourses" runat="server" CssClass="grid" AutoGenerateColumns="false" GridLines="None"
                  EmptyDataText="You aren't approved for any course yet. See Teaching courses for your next step.">
        <Columns>
            <asp:BoundField DataField="course_name" HeaderText="Course" />
            <asp:BoundField DataField="subject_category" HeaderText="Subject" />
            <asp:BoundField DataField="course_language" HeaderText="Language" />
            <asp:BoundField DataField="hourly_rate" HeaderText="Hourly rate" DataFormatString="{0:0.00}" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
            <asp:BoundField DataField="authorized_date" HeaderText="Approved on" DataFormatString="{0:dd/MM/yyyy}" />
        </Columns>
    </asp:GridView>

    <h2>Shortcuts</h2>
    <div class="tiles"><%= SiteMenu.TilesHtml(this) %></div>
</asp:Content>
