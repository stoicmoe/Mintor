<%@ Page Title="Feedback and review" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SessionFeedback.aspx.cs" Inherits="Mintor.Student.SessionFeedback" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <p><a href="PastSessions.aspx">Back to my past sessions</a></p>
    <h1><asp:Literal ID="litCourse" runat="server" Mode="Encode" /></h1>
    <p class="lead"><asp:Literal ID="litWhen" runat="server" Mode="Encode" /></p>
    <div class="card">
        <h2>Review the tutor</h2>
        <asp:Panel ID="pnlReviewed" runat="server">
            <p><strong><asp:Literal ID="litStars" runat="server" Mode="Encode" /></strong></p>
            <p><asp:Literal ID="litComments" runat="server" Mode="Encode" /></p>
        </asp:Panel>
        <asp:Panel ID="pnlReview" runat="server">
            <asp:RadioButtonList ID="rblRating" runat="server" RepeatLayout="Flow" RepeatDirection="Horizontal" CssClass="choices">
                <asp:ListItem Value="5">5 stars</asp:ListItem>
                <asp:ListItem Value="4">4 stars</asp:ListItem>
                <asp:ListItem Value="3">3 stars</asp:ListItem>
                <asp:ListItem Value="2">2 stars</asp:ListItem>
                <asp:ListItem Value="1">1 star</asp:ListItem>
            </asp:RadioButtonList>
            <label>Comments (optional) <asp:TextBox ID="txtComments" runat="server" TextMode="MultiLine" ValidateRequestMode="Disabled" Rows="3" MaxLength="500" /></label>
            <p class="hint">A review counts towards the tutor's rating and cannot be changed.</p>
            <p class="actions"><asp:Button ID="btnReview" runat="server" Text="Submit review" CssClass="button" OnClick="btnReview_Click" /></p>
        </asp:Panel>
    </div>
    <div class="card">
        <h2>Feedback on the session</h2>
        <label>What went well, what did not? <asp:TextBox ID="txtFeedback" runat="server" TextMode="MultiLine" ValidateRequestMode="Disabled" Rows="4" MaxLength="500" /></label>
        <p class="hint">You can change your feedback later. The new text replaces the old one.</p>
        <p class="actions"><asp:Button ID="btnFeedback" runat="server" Text="Save feedback" CssClass="button" OnClick="btnFeedback_Click" /></p>
    </div>
</asp:Content>
