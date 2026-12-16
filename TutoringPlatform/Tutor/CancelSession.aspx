<%@ Page Title="Cancel or hand over" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CancelSession.aspx.cs" Inherits="Mintor.Tutor.CancelSession" %>
<%@ Register Src="~/Shared/ConfirmStep.ascx" TagPrefix="uc" TagName="ConfirmStep" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <p><a href="MySchedule.aspx">Back to my schedule</a></p>
    <h1><asp:Literal ID="litCourse" runat="server" Mode="Encode" /></h1>
    <p class="lead"><asp:Literal ID="litWhen" runat="server" Mode="Encode" /></p>
    <uc:ConfirmStep ID="ucConfirm" runat="server" OnConfirmed="ucConfirm_Confirmed" OnCancelled="ucConfirm_Cancelled" />
    <asp:Panel ID="pnlOptions" runat="server">
        <div class="card">
            <h2>Hand it to a substitute</h2>
            <p>The session takes place as planned and the students keep their seats.</p>
            <p id="pNobody" runat="server" class="empty">No other tutor can cover this session. A substitute has to be approved for the course and free at that time.</p>
            <asp:Panel ID="pnlSubstitute" runat="server">
                <label>Substitute <asp:DropDownList ID="ddlSubstitute" runat="server" /></label>
                <p class="actions"><asp:Button ID="btnHandOver" runat="server" Text="Hand over" CssClass="button" OnClick="btnHandOver_Click" /></p>
            </asp:Panel>
        </div>
        <div class="card">
            <h2>Cancel it</h2>
            <p><asp:Literal ID="litCancel" runat="server" Mode="Encode" /></p>
            <p class="actions"><asp:Button ID="btnCancel" runat="server" Text="Cancel session" CssClass="button danger" OnClick="btnCancel_Click" /></p>
        </div>
    </asp:Panel>
</asp:Content>
