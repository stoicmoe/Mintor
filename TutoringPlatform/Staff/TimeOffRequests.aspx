<%@ Page Title="Time-off requests" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="TimeOffRequests.aspx.cs" Inherits="Mintor.Staff.TimeOffRequests" %>
<%@ Register Src="~/Shared/ConfirmStep.ascx" TagPrefix="uc" TagName="ConfirmStep" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Time-off requests</h1>
    <p class="lead">When you approve, each session in the period goes to the least busy eligible tutor. A session nobody can cover is cancelled and its students are refunded.</p>
    <uc:ConfirmStep ID="ucConfirm" runat="server" OnConfirmed="ucConfirm_Confirmed" OnCancelled="ucConfirm_Cancelled" />
    <asp:Panel ID="pnlList" runat="server">
        <p id="pEmpty" runat="server" class="empty">No time-off request is waiting.</p>
        <asp:Repeater ID="rptRequests" runat="server" OnItemCommand="rptRequests_ItemCommand"><ItemTemplate>
            <div class="card">
                <div class="title">
                    <h2><%#: Eval("tutor_name") %>, <%#: Fmt.Day(Eval("start_date")) %> to <%#: Fmt.Day(Eval("end_date")) %></h2>
                    <span class="badge wait">Pending</span>
                </div>
                <p><%#: Fmt.Text(Eval("reason")) %></p>
                <h3>Sessions affected: <%#: Eval("overlapping_sessions") %></h3>
                <asp:Repeater runat="server" DataSource='<%# Affected(Eval("tutor_id"), Eval("start_date"), Eval("end_date")) %>'>
                    <HeaderTemplate><table><tr><th>When</th><th>Course</th><th class="num">Booked</th><th class="num">Possible substitutes</th></tr></HeaderTemplate>
                    <ItemTemplate><tr>
                        <td><%#: Fmt.When(Eval("scheduled_start_time")) %></td><td><%#: Eval("course_name") %></td>
                        <td class="num"><%#: Eval("booked_count") %></td>
                        <td class="num"><%#: (int)Eval("substitutes") == 0 ? "None, it will be cancelled" : Eval("substitutes").ToString() %></td>
                    </tr></ItemTemplate>
                    <FooterTemplate></table></FooterTemplate>
                </asp:Repeater>
                <p class="actions">
                    <asp:Button runat="server" CssClass="button small" Text="Approve" CommandName="Approved" CommandArgument='<%# Eval("request_id") %>' />
                    <asp:Button runat="server" CssClass="button small danger" Text="Reject" CommandName="Rejected" CommandArgument='<%# Eval("request_id") %>' />
                </p>
            </div>
        </ItemTemplate></asp:Repeater>
    </asp:Panel>
</asp:Content>
