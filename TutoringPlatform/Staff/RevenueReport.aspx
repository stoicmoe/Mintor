<%@ Page Title="Revenue" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="RevenueReport.aspx.cs" Inherits="Mintor.Staff.RevenueReport" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Revenue of a period</h1>
    <div class="card row">
        <label>From <asp:TextBox ID="txtFrom" runat="server" TextMode="Date" /></label>
        <label>To <asp:TextBox ID="txtTo" runat="server" TextMode="Date" /></label>
        <asp:Button ID="btnShow" runat="server" Text="Show" CssClass="button" OnClick="btnShow_Click" />
    </div>
    <asp:Panel ID="pnlReport" runat="server">
        <p class="lead"><asp:Literal ID="litAnswer" runat="server" Mode="Encode" /></p>
        <asp:Repeater ID="rptSubjects" runat="server">
            <HeaderTemplate><table><tr><th>Subject</th><th class="num">Completed sessions</th><th class="num">Revenue</th><th>Share</th><th class="num">Paid to tutors</th><th class="num">Platform keeps</th></tr></HeaderTemplate>
            <ItemTemplate><tr>
                <td><%#: Eval("subject_category") %></td><td class="num"><%#: Eval("completed_sessions") %></td>
                <td class="num"><%#: Fmt.Money(Eval("gross_revenue")) %></td>
                <td><div class="bar"><i style="width:<%#: Share(Eval("gross_revenue")) %>%"></i></div> <small><%#: Share(Eval("gross_revenue")) %>%</small></td>
                <td class="num"><%#: Fmt.Money(Eval("tutor_payouts")) %></td><td class="num"><%#: Fmt.Money(Eval("platform_commission")) %></td>
            </tr></ItemTemplate>
            <FooterTemplate><tr class="total"><td>Total</td><td class="num"><%#: Total("completed_sessions") %></td><td class="num"><%#: Fmt.Money(Total("gross_revenue")) %></td><td></td>
                <td class="num"><%#: Fmt.Money(Total("tutor_payouts")) %></td><td class="num"><%#: Fmt.Money(Total("platform_commission")) %></td></tr></table></FooterTemplate>
        </asp:Repeater>
    </asp:Panel>
</asp:Content>
