<%@ Page Title="Pending documents" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="PendingDocuments.aspx.cs" Inherits="Mintor.Staff.PendingDocuments" %>
<%@ Register Src="~/Shared/ConfirmStep.ascx" TagPrefix="uc" TagName="ConfirmStep" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Pending documents</h1>
    <p class="lead">Open each file, then verify or reject it. A verified Tutor Certification makes its tutor Verified.</p>
    <uc:ConfirmStep ID="ucConfirm" runat="server" OnConfirmed="ucConfirm_Confirmed" OnCancelled="ucConfirm_Cancelled" />
    <asp:Panel ID="pnlList" runat="server">
        <p id="pEmpty" runat="server" class="empty">No document is waiting. Well done.</p>
        <asp:Repeater ID="rptDocuments" runat="server" OnItemCommand="rptDocuments_ItemCommand">
            <HeaderTemplate><table><tr><th>Uploaded by</th><th>Type</th><th>File</th><th>Description</th><th>Uploaded</th><th>Tutor status</th><th></th></tr></HeaderTemplate>
            <ItemTemplate><tr>
                <td><%#: Eval("uploader_name") %></td>
                <td><%#: Eval("document_type") %></td>
                <td><a target="_blank" href="<%#: ResolveUrl("~/Shared/DocumentFile.ashx?id=" + Eval("document_id")) %>"><%#: Eval("file_name") %></a> <small><%#: Fmt.FileSize(Eval("file_size")) %></small></td>
                <td><%#: Fmt.Text(Eval("description")) %></td>
                <td><%#: Fmt.Day(Eval("upload_date")) %></td>
                <td><span class="<%#: Fmt.Badge(Eval("tutor_verification_status")) %>"><%#: Eval("tutor_verification_status") == DBNull.Value ? "Not a tutor" : Eval("tutor_verification_status") %></span></td>
                <td class="nowrap">
                    <asp:Button runat="server" CssClass="button small" Text="Verify" CommandName="Verified" CommandArgument='<%# Eval("document_id") %>' />
                    <asp:Button runat="server" CssClass="button small danger" Text="Reject" CommandName="Rejected" CommandArgument='<%# Eval("document_id") %>' />
                </td>
            </tr></ItemTemplate>
            <FooterTemplate></table></FooterTemplate>
        </asp:Repeater>
    </asp:Panel>
</asp:Content>
