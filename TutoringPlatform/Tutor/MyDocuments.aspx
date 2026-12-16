<%@ Page Title="My documents" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MyDocuments.aspx.cs" Inherits="Mintor.Tutor.MyDocuments" %>
<%@ Register Src="~/Shared/DocumentUpload.ascx" TagPrefix="uc" TagName="DocumentUpload" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>My documents</h1>
    <p class="lead"><asp:Literal ID="litStatus" runat="server" Mode="Encode" /></p>
    <div class="card">
        <h2>Upload a document</h2>
        <label>Type
            <asp:DropDownList ID="ddlType" runat="server">
                <asp:ListItem>Tutor Certification</asp:ListItem>
                <asp:ListItem>Government ID</asp:ListItem>
            </asp:DropDownList>
        </label>
        <uc:DocumentUpload ID="ucUpload" runat="server" />
        <p class="actions"><asp:Button ID="btnUpload" runat="server" Text="Upload" CssClass="button" OnClick="btnUpload_Click" /></p>
    </div>
    <h2>What you uploaded</h2>
    <p id="pEmpty" runat="server" class="empty">You have not uploaded a document yet.</p>
    <asp:Repeater ID="rptDocuments" runat="server">
        <HeaderTemplate><table><tr><th>Type</th><th>File</th><th>Description</th><th>Uploaded</th><th>Status</th><th>Checked by</th></tr></HeaderTemplate>
        <ItemTemplate><tr>
            <td><%#: Eval("document_type") %></td>
            <td><a target="_blank" href="<%#: ResolveUrl("~/Shared/DocumentFile.ashx?id=" + Eval("document_id")) %>"><%#: Eval("file_name") %></a> <small><%#: Fmt.FileSize(Eval("file_size")) %></small></td>
            <td><%#: Fmt.Text(Eval("description")) %></td>
            <td><%#: Fmt.Day(Eval("upload_date")) %></td>
            <td><span class="<%#: Fmt.Badge(Eval("verification_status")) %>"><%#: Eval("verification_status") %></span></td>
            <td><%#: Fmt.Text(Eval("verified_by")) %></td>
        </tr></ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</asp:Content>
