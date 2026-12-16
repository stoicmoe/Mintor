<%@ Page Title="Users" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Users.aspx.cs" Inherits="Mintor.Staff.Users" %>
<%@ Register Src="~/Shared/ConfirmStep.ascx" TagPrefix="uc" TagName="ConfirmStep" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Users</h1>
    <p class="lead">Suspending an account cancels its upcoming sessions and bookings and refunds the students. Staff accounts cannot be suspended.</p>
    <uc:ConfirmStep ID="ucConfirm" runat="server" OnConfirmed="ucConfirm_Confirmed" OnCancelled="ucConfirm_Cancelled" />
    <asp:Panel ID="pnlList" runat="server">
        <div class="card row">
            <label>Role
                <asp:DropDownList ID="ddlRole" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                    <asp:ListItem Value="">All roles</asp:ListItem>
                    <asp:ListItem>Student</asp:ListItem><asp:ListItem>Tutor</asp:ListItem><asp:ListItem>Peer Tutor</asp:ListItem>
                    <asp:ListItem>Support Agent</asp:ListItem><asp:ListItem>Team Lead</asp:ListItem>
                </asp:DropDownList>
            </label>
            <label>Status
                <asp:DropDownList ID="ddlStatus" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                    <asp:ListItem Value="">All statuses</asp:ListItem>
                    <asp:ListItem>Active</asp:ListItem><asp:ListItem>Suspended</asp:ListItem>
                </asp:DropDownList>
            </label>
        </div>
        <p id="pEmpty" runat="server" class="empty">No user matches these filters.</p>
        <asp:Repeater ID="rptUsers" runat="server" OnItemCommand="rptUsers_ItemCommand">
            <HeaderTemplate><table><tr><th>Name</th><th>Username</th><th>Email</th><th>Role</th><th>Status</th><th>Registered</th><th></th></tr></HeaderTemplate>
            <ItemTemplate><tr>
                <td><%#: Eval("full_name") %></td><td><%#: Eval("username") %></td><td><%#: Eval("email") %></td>
                <td><%#: Eval("role") %></td>
                <td><span class="<%#: Fmt.Badge(Eval("account_status")) %>"><%#: Eval("account_status") %></span></td>
                <td><%#: Fmt.Day(Eval("registration_date")) %></td>
                <td>
                    <asp:Button runat="server" CssClass="button small danger" Text="Suspend" CommandName="Suspend" CommandArgument='<%# Eval("user_id") %>'
                        Visible='<%# "Active".Equals(Eval("account_status")) && !IsStaff(Eval("role")) %>' />
                    <asp:Button runat="server" CssClass="button small" Text="Reactivate" CommandName="Reactivate" CommandArgument='<%# Eval("user_id") %>'
                        Visible='<%# "Suspended".Equals(Eval("account_status")) %>' />
                </td>
            </tr></ItemTemplate>
            <FooterTemplate></table></FooterTemplate>
        </asp:Repeater>
    </asp:Panel>
</asp:Content>
