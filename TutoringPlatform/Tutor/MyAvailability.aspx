<%@ Page Title="Availability" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MyAvailability.aspx.cs" Inherits="Mintor.Tutor.MyAvailability" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>My weekly availability</h1>
    <p class="lead">Students can only book sessions you create inside these slots.</p>
    <div class="card row">
        <label>Day
            <asp:DropDownList ID="ddlDay" runat="server">
                <asp:ListItem>Monday</asp:ListItem><asp:ListItem>Tuesday</asp:ListItem><asp:ListItem>Wednesday</asp:ListItem>
                <asp:ListItem>Thursday</asp:ListItem><asp:ListItem>Friday</asp:ListItem><asp:ListItem>Saturday</asp:ListItem><asp:ListItem>Sunday</asp:ListItem>
            </asp:DropDownList>
        </label>
        <label>From <asp:TextBox ID="txtStart" runat="server" TextMode="Time" /></label>
        <label>To <asp:TextBox ID="txtEnd" runat="server" TextMode="Time" /></label>
        <asp:Button ID="btnAdd" runat="server" Text="Add slot" CssClass="button" OnClick="btnAdd_Click" />
    </div>
    <div class="week">
        <asp:Repeater ID="rptDays" runat="server"><ItemTemplate>
            <div class="day">
                <h3><%#: Container.DataItem %></h3>
                <asp:Repeater ID="rptSlots" runat="server" DataSource='<%# SlotsOf((string)Container.DataItem) %>' OnItemCommand="rptSlots_ItemCommand"><ItemTemplate>
                    <div class="slot">
                        <strong><%#: Fmt.Time(Eval("start_time")) %> to <%#: Fmt.Time(Eval("end_time")) %></strong>
                        <small><%#: (int)Eval("upcoming_sessions") == 0 ? "No upcoming session" : Fmt.Count((int)Eval("upcoming_sessions"), "upcoming session", "upcoming sessions") %></small>
                        <asp:Button runat="server" CssClass="button plain small" Text="Remove" CommandName="Remove" CommandArgument='<%# Eval("slot_no") %>' Visible='<%# (int)Eval("upcoming_sessions") == 0 %>' />
                    </div>
                </ItemTemplate></asp:Repeater>
                <p class="empty" runat="server" visible='<%# SlotsOf((string)Container.DataItem).Count == 0 %>'>No slot</p>
            </div>
        </ItemTemplate></asp:Repeater>
    </div>
    <p class="hint">A slot with an upcoming session cannot be removed. Cancel the session or hand it to a substitute in My schedule first.</p>
</asp:Content>
