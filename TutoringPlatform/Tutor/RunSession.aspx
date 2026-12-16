<%@ Page Title="Run a session" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="RunSession.aspx.cs" Inherits="Mintor.Tutor.RunSession" %>
<%@ Register Src="~/Shared/ConfirmStep.ascx" TagPrefix="uc" TagName="ConfirmStep" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <p><a href="MySchedule.aspx">Back to my schedule</a></p>
    <div class="title"><h1><asp:Literal ID="litCourse" runat="server" Mode="Encode" /></h1><asp:Label ID="lblStatus" runat="server" /></div>
    <p class="lead"><asp:Literal ID="litWhen" runat="server" Mode="Encode" /></p>
    <uc:ConfirmStep ID="ucConfirm" runat="server" OnConfirmed="ucConfirm_Confirmed" OnCancelled="ucConfirm_Cancelled" />
    <asp:Panel ID="pnlSummary" runat="server" Visible="false" CssClass="figures">
        <div><strong><asp:Literal ID="litReleased" runat="server" Mode="Encode" /></strong><span>released for this session</span></div>
        <div><strong><asp:Literal ID="litNet" runat="server" Mode="Encode" /></strong><span>for you, after the 15% commission</span></div>
        <div><strong><asp:Literal ID="litRefunded" runat="server" Mode="Encode" /></strong><span>refunded to Excused students</span></div>
    </asp:Panel>
    <asp:Panel ID="pnlStudents" runat="server" CssClass="card">
        <h2>Attendance</h2>
        <p id="pEmpty" runat="server" class="empty">Nobody booked this session, so there is nothing to complete.</p>
        <asp:Repeater ID="rptStudents" runat="server">
            <HeaderTemplate><table><tr><th>Student</th><th class="num">Paid</th><th>Attendance</th></tr></HeaderTemplate>
            <ItemTemplate><tr>
                <td><%#: Eval("student_name") %><asp:HiddenField ID="hidStudent" runat="server" Value='<%# Eval("student_id") %>' /></td>
                <td class="num"><%#: Fmt.Money(Eval("payment_amount")) %></td>
                <td>
                    <asp:RadioButtonList ID="rblAttendance" runat="server" RepeatLayout="Flow" RepeatDirection="Horizontal" CssClass="choices" Visible='<%# CanMark %>' SelectedValue='<%# Eval("attendance_status") == DBNull.Value ? "" : Eval("attendance_status") %>'>
                        <asp:ListItem Value="" Text="Not marked" />
                        <asp:ListItem>Attended</asp:ListItem>
                        <asp:ListItem>Absent</asp:ListItem>
                        <asp:ListItem>Excused</asp:ListItem>
                    </asp:RadioButtonList>
                    <span class='<%# Fmt.Badge(Eval("attendance_status")) %>' runat="server" visible='<%# !CanMark %>'><%#: Fmt.Text(Eval("attendance_status")) %></span>
                </td>
            </tr></ItemTemplate>
            <FooterTemplate></table></FooterTemplate>
        </asp:Repeater>
        <asp:Panel ID="pnlButtons" runat="server">
            <p class="hint"><asp:Literal ID="litHint" runat="server" Mode="Encode" /></p>
            <p class="actions">
                <asp:Button ID="btnSave" runat="server" Text="Save attendance" CssClass="button plain" OnClick="btnSave_Click" />
                <asp:Button ID="btnComplete" runat="server" Text="Complete session" CssClass="button" OnClick="btnComplete_Click" />
            </p>
        </asp:Panel>
    </asp:Panel>
</asp:Content>
