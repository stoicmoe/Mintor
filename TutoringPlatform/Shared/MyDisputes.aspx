<%@ Page Title="Disputes" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MyDisputes.aspx.cs" Inherits="Mintor.Shared.MyDisputes" %>
<%@ Register Src="~/Shared/DocumentUpload.ascx" TagPrefix="uc" TagName="DocumentUpload" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <div class="title"><h1>My disputes</h1><a class="button" href="RaiseDispute.aspx">Raise a dispute</a></div>
    <asp:Panel ID="pnlEvidence" runat="server" Visible="false" CssClass="card">
        <h2><asp:Literal ID="litEvidence" runat="server" Mode="Encode" /></h2>
        <uc:DocumentUpload ID="ucUpload" runat="server" />
        <p class="actions">
            <asp:Button ID="btnUpload" runat="server" Text="Add evidence" CssClass="button" OnClick="btnUpload_Click" />
            <a class="button plain" href="MyDisputes.aspx">Go back</a>
        </p>
    </asp:Panel>
    <p id="pEmpty" runat="server" class="empty">You have not raised a dispute.</p>
    <asp:Repeater ID="rptDisputes" runat="server"><ItemTemplate>
        <div class="card">
            <div class="title">
                <h2><%#: Eval("category") %> dispute<%#: Eval("course_name") == DBNull.Value ? "" : " about " + Eval("course_name") %></h2>
                <span class="<%#: Fmt.Badge(Eval("status")) %>"><%#: Eval("status") %></span>
            </div>
            <p><%#: Eval("description") %></p>
            <dl>
                <dt>Raised on</dt><dd><%#: Fmt.Day(Eval("submission_date")) %></dd>
                <dt>Session</dt><dd><%#: Fmt.When(Eval("scheduled_start_time")) %></dd>
                <dt>Payment</dt><dd><%#: Fmt.Money(Eval("payment_amount")) %></dd>
                <dt><%#: "Resolved".Equals(Eval("status")) ? "Handled by" : "With" %></dt><dd><%#: Fmt.Text(Eval("handler_name")) %></dd>
            </dl>
            <p class="actions">
                <asp:Repeater runat="server" DataSource='<%# EvidenceOf(Eval("dispute_id")) %>'><ItemTemplate>
                    <a target="_blank" href="DocumentFile.ashx?id=<%#: Eval("document_id") %>"><%#: Eval("file_name") %></a>
                </ItemTemplate></asp:Repeater>
                <a class="button plain small" runat="server" visible='<%# !"Resolved".Equals(Eval("status")) %>' href='<%# "MyDisputes.aspx?evidence=" + Eval("dispute_id") %>'>Add evidence</a>
            </p>
        </div>
    </ItemTemplate></asp:Repeater>
</asp:Content>
