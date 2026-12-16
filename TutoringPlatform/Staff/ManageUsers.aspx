<%@ Page Title="Manage users" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ManageUsers.aspx.cs" Inherits="Mintor.Staff.ManageUsers" %>
<%@ MasterType VirtualPath="~/Site.Master" %>
<%@ Register Src="~/Shared/ConfirmStep.ascx" TagPrefix="uc" TagName="ConfirmStep" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Manage users</h1>
    <p class="lead">Add anyone, remove anyone. Removing a user deletes their sessions, bookings and wallet history for good.</p>
    <uc:ConfirmStep ID="ucConfirm" runat="server" OnConfirmed="ucConfirm_Confirmed" OnCancelled="ucConfirm_Cancelled" />

    <asp:Panel ID="pnlMain" runat="server">
        <div class="card">
            <h2>Add a user</h2>
            <div class="row">
                <label>Role
                    <asp:DropDownList ID="ddlNewRole" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlNewRole_Changed" CausesValidation="false">
                        <asp:ListItem>Student</asp:ListItem>
                        <asp:ListItem>Tutor</asp:ListItem>
                        <asp:ListItem>Support Agent</asp:ListItem>
                        <asp:ListItem>Team Lead</asp:ListItem>
                    </asp:DropDownList>
                </label>
                <label>First name <asp:TextBox ID="txtFirst" runat="server" MaxLength="30" /></label>
                <label>Last name <asp:TextBox ID="txtLast" runat="server" MaxLength="30" /></label>
            </div>
            <div class="row">
                <label>Username <asp:TextBox ID="txtUsername" runat="server" MaxLength="30" /></label>
                <label>Password <asp:TextBox ID="txtPassword" runat="server" MaxLength="30" /></label>
                <label>Email <asp:TextBox ID="txtEmail" runat="server" MaxLength="100" TextMode="Email" /></label>
            </div>
            <asp:Panel ID="pnlTutor" runat="server" CssClass="row" Visible="false">
                <label>Years of experience <asp:TextBox ID="txtYears" runat="server" Text="0" /></label>
                <label>Hourly rate <asp:TextBox ID="txtRate" runat="server" placeholder="e.g. 150.00" /></label>
            </asp:Panel>
            <p class="actions"><asp:Button ID="btnAdd" runat="server" Text="Add user" CssClass="button" OnClick="btnAdd_Click" /></p>
        </div>

        <div class="title">
            <h2>Everyone</h2>
            <label>Show
                <asp:DropDownList ID="ddlFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_Changed">
                    <asp:ListItem Value="">All roles</asp:ListItem>
                    <asp:ListItem>Student</asp:ListItem><asp:ListItem>Tutor</asp:ListItem><asp:ListItem>Peer Tutor</asp:ListItem>
                    <asp:ListItem>Support Agent</asp:ListItem><asp:ListItem>Team Lead</asp:ListItem><asp:ListItem>Admin</asp:ListItem>
                </asp:DropDownList>
            </label>
        </div>
        <p id="pEmpty" runat="server" class="empty">Nobody here yet.</p>
        <asp:Repeater ID="rptUsers" runat="server" OnItemCommand="rptUsers_ItemCommand">
            <HeaderTemplate><table><tr><th>Name</th><th>Username</th><th>Email</th><th>Role</th><th>Status</th><th>Joined</th><th></th></tr></HeaderTemplate>
            <ItemTemplate><tr>
                <td><%#: Eval("full_name") %></td><td><%#: Eval("username") %></td><td><%#: Eval("email") %></td>
                <td><%#: Eval("role") %></td>
                <td><span class="<%#: Fmt.Badge(Eval("account_status")) %>"><%#: Eval("account_status") %></span></td>
                <td><%#: Fmt.Day(Eval("registration_date")) %></td>
                <td>
                    <asp:Button runat="server" CssClass="button small danger" Text="Remove" CommandName="Remove" CausesValidation="false"
                        CommandArgument='<%# Eval("user_id") %>' Visible='<%# !"Admin".Equals(Eval("role")) %>' />
                </td>
            </tr></ItemTemplate>
            <FooterTemplate></table></FooterTemplate>
        </asp:Repeater>
    </asp:Panel>
</asp:Content>
