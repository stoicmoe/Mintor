<%@ Page Title="Dispute" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DisputeDetails.aspx.cs" Inherits="Mintor.Staff.DisputeDetails" %>
<%@ Register Src="~/Shared/ConfirmStep.ascx" TagPrefix="uc" TagName="ConfirmStep" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <p><a href="MyDisputes.aspx">Back to my disputes</a></p>
    <div class="title"><h1><asp:Literal ID="litTitle" runat="server" Mode="Encode" /></h1><asp:Label ID="lblStatus" runat="server" /></div>
    <uc:ConfirmStep ID="ucConfirm" runat="server" OnConfirmed="ucConfirm_Confirmed" OnCancelled="ucConfirm_Cancelled" />
    <div class="card">
        <p><asp:Literal ID="litDescription" runat="server" Mode="Encode" /></p>
        <dl>
            <asp:Repeater ID="rptFacts" runat="server"><ItemTemplate><dt><%#: Eval("Key") %></dt><dd><%#: Eval("Value") %></dd></ItemTemplate></asp:Repeater>
        </dl>
    </div>
    <div class="card">
        <h2>Evidence</h2>
        <p id="pNoEvidence" runat="server" class="empty">No evidence was attached.</p>
        <asp:Repeater ID="rptEvidence" runat="server">
            <HeaderTemplate><table><tr><th>File</th><th>Description</th><th>Uploaded</th></tr></HeaderTemplate>
            <ItemTemplate><tr>
                <td><a target="_blank" href="../Shared/DocumentFile.ashx?id=<%#: Eval("document_id") %>"><%#: Eval("file_name") %></a> <small><%#: Fmt.FileSize(Eval("file_size")) %></small></td>
                <td><%#: Fmt.Text(Eval("description")) %></td>
                <td><%#: Fmt.Day(Eval("upload_date")) %></td>
            </tr></ItemTemplate>
            <FooterTemplate></table></FooterTemplate>
        </asp:Repeater>
    </div>
    <asp:Panel ID="pnlDecide" runat="server" CssClass="card">
        <h2>Decide</h2>
        <p><asp:Literal ID="litMaxRefund" runat="server" Mode="Encode" /></p>
        <asp:Panel ID="pnlRefund" runat="server">
            <label>Refund (leave empty for none) <asp:TextBox ID="txtRefund" runat="server" TextMode="Number" step="0.01" min="0" /></label>
        </asp:Panel>
        <p class="actions">
            <asp:Button ID="btnResolve" runat="server" Text="Resolve" CssClass="button" OnClick="btnResolve_Click" />
            <asp:Button ID="btnEscalate" runat="server" Text="Escalate to a Team Lead" CssClass="button plain" OnClick="btnEscalate_Click" />
        </p>
    </asp:Panel>
</asp:Content>
