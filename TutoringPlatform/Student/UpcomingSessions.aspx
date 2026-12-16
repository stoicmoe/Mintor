<%@ Page Title="Upcoming sessions" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="UpcomingSessions.aspx.cs" Inherits="Mintor.Student.UpcomingSessions" %>
<%@ Register Src="~/Shared/ConfirmStep.ascx" TagPrefix="uc" TagName="ConfirmStep" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>My upcoming sessions</h1>
    <p class="lead">You can cancel a booking and get the full price back up to 24 hours before the session starts.</p>
    <uc:ConfirmStep ID="ucConfirm" runat="server" OnConfirmed="ucConfirm_Confirmed" OnCancelled="ucConfirm_Cancelled" />
    <asp:Panel ID="pnlSessions" runat="server">
        <p id="pEmpty" runat="server" class="empty">You have no upcoming session. <a href="FindTutor.aspx">Find a tutor</a></p>
        <asp:Repeater ID="rptSessions" runat="server" OnItemCommand="rptSessions_ItemCommand">
            <HeaderTemplate><table><tr><th>When</th><th>Course</th><th>Tutor</th><th>Type</th><th class="num">Price</th><th></th></tr></HeaderTemplate>
            <ItemTemplate><tr>
                <td><%#: Fmt.When(Eval("scheduled_start_time")) %><br /><small><%#: Eval("duration") %> minutes</small></td>
                <td><%#: Eval("course_name") %></td><td><%#: Eval("tutor_name") %></td><td><%#: Eval("session_type") %></td><td class="num"><%#: Fmt.Money(Eval("price")) %></td>
                <td>
                    <asp:Button runat="server" CssClass="button small plain" Text="Cancel booking" CommandArgument='<%# Eval("session_id") %>' Visible='<%# Eval("can_cancel") %>' />
                    <small runat="server" visible='<%# !(bool)Eval("can_cancel") %>'>Too late to cancel: it starts in <%#: Fmt.Span((int)Eval("minutes_left")) %>, fewer than 24 hours.</small>
                </td>
            </tr></ItemTemplate>
            <FooterTemplate></table></FooterTemplate>
        </asp:Repeater>
    </asp:Panel>
</asp:Content>
