<%@ Page Title="Log in" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="Mintor.Account.Login" %>
<%@ MasterType VirtualPath="~/Site.Master" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card narrow">
        <h1>Welcome back</h1>
        <p class="hint">Log in with your username and password.</p>
        <div class="form">
            <label>I am a</label>
            <asp:RadioButtonList ID="rblType" runat="server" RepeatDirection="Horizontal" RepeatLayout="Flow" CssClass="choices">
                <asp:ListItem Value="Student" Selected="True">Student</asp:ListItem>
                <asp:ListItem Value="Tutor">Tutor</asp:ListItem>
                <asp:ListItem Value="Staff">Staff</asp:ListItem>
            </asp:RadioButtonList>

            <label>Username</label>
            <asp:TextBox ID="txtUsername" runat="server" MaxLength="30" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername" CssClass="val" Display="Dynamic" ErrorMessage="Enter your username." />

            <label>Password</label>
            <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword" CssClass="val" Display="Dynamic" ErrorMessage="Enter your password." />

            <asp:Button ID="btnLogin" runat="server" Text="Log in" CssClass="button wide" OnClick="btnLogin_Click" />
        </div>
        <p class="hint">New here? <asp:HyperLink runat="server" NavigateUrl="~/Account/Register.aspx" Text="Create an account" />.</p>
    </div>
</asp:Content>
