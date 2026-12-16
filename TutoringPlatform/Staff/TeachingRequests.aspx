<%@ Page Title="Teaching requests" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="TeachingRequests.aspx.cs" Inherits="Mintor.Staff.TeachingRequests" %>
<%@ Register Src="~/Shared/ConfirmStep.ascx" TagPrefix="uc" TagName="ConfirmStep" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Teaching requests</h1>
    <p class="lead">A request can be approved when the tutor passed the assessment and is Verified, or is a peer tutor who completed the course.</p>
    <uc:ConfirmStep ID="ucConfirm" runat="server" OnConfirmed="ucConfirm_Confirmed" OnCancelled="ucConfirm_Cancelled" />
    <asp:Panel ID="pnlList" runat="server">
        <p id="pEmpty" runat="server" class="empty">No teaching request is waiting.</p>
        <asp:Repeater ID="rptRequests" runat="server" OnItemCommand="rptRequests_ItemCommand">
            <HeaderTemplate><table><tr><th>Tutor</th><th>Course</th><th>Assessment</th><th>Tutor status</th><th class="num">Hourly rate</th><th>Can be approved?</th><th></th></tr></HeaderTemplate>
            <ItemTemplate><tr>
                <td><%#: Eval("tutor_name") %> <span class="badge" runat="server" visible='<%# Eval("is_peer_tutor") %>'>Peer tutor</span></td>
                <td><%#: Eval("course_name") %></td>
                <td><span class="<%#: Fmt.Badge(Eval("assessment_result")) %>"><%#: Eval("assessment_result") == DBNull.Value ? "Not taken" : Eval("assessment_result") + " (" + Eval("assessment_score") + ")" %></span></td>
                <td><span class="<%#: Fmt.Badge(Eval("verification_status")) %>"><%#: Eval("verification_status") %></span><%#: (bool)Eval("completed_enrollment") ? " · completed the course" : "" %></td>
                <td class="num"><%#: Fmt.Money(Eval("hourly_rate")) %></td>
                <td><span class="<%# (bool)Eval("can_be_approved") ? "badge good" : "badge bad" %>"><%#: (bool)Eval("can_be_approved") ? "Yes" : "Not yet" %></span></td>
                <td class="nowrap">
                    <asp:Button runat="server" CssClass="button small" Text="Approve" CommandName="Approved" CommandArgument='<%# Eval("tutor_id") + "|" + Eval("course_id") %>' Visible='<%# Eval("can_be_approved") %>' />
                    <asp:Button runat="server" CssClass="button small danger" Text="Reject" CommandName="Rejected" CommandArgument='<%# Eval("tutor_id") + "|" + Eval("course_id") %>' />
                </td>
            </tr></ItemTemplate>
            <FooterTemplate></table></FooterTemplate>
        </asp:Repeater>
    </asp:Panel>
</asp:Content>
