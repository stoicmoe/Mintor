<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="RatingSummary.ascx.cs" Inherits="Mintor.Shared.RatingSummary" %>
<%-- Rating block for one tutor, from dbo.My_Rating_Summary. Used by Tutor/Performance (3.5g)
     and on the tutor page a student opens (3.7a). See Tutor/Performance.aspx:
       1. Register directive with Src="~/Shared/RatingSummary.ascx" TagPrefix="uc" TagName="RatingSummary".
       2. Put uc:RatingSummary ID="rating" runat="server" on the page.
       3. In Page_Load, on every request:  rating.TutorId = tutorId;   --%>
<div class="rating">
    <asp:Panel ID="pnlNone" runat="server" Visible="false" CssClass="muted">No reviews yet.</asp:Panel>
    <asp:Panel ID="pnlRating" runat="server">
        <div class="rating-avg">
            <asp:Label ID="lblAvg" runat="server" CssClass="big" /> out of 5
            <asp:Label ID="lblCount" runat="server" CssClass="muted" />
        </div>
        <asp:Repeater ID="rptStars" runat="server">
            <ItemTemplate>
                <div class="rating-row">
                    <span class="rating-label"><%# Eval("Label") %></span>
                    <span class="rating-bar"><span style='width:<%# Eval("Percent") %>%'></span></span>
                    <span class="rating-count"><%# Eval("Count") %></span>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </asp:Panel>
</div>
