<%@ Page Title="Create a staff account" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CreateStaff.aspx.cs" Inherits="Mintor.Staff.CreateStaff" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <h1>Create a staff account</h1>
    <div class="card narrow">
        <div class="row">
            <label>Role
                <asp:DropDownList ID="ddlRole" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlRole_Changed">
                    <asp:ListItem>Support Agent</asp:ListItem>
                    <asp:ListItem>Team Lead</asp:ListItem>
                </asp:DropDownList>
            </label>
            <label id="lblLead" runat="server">Their Team Lead <asp:DropDownList ID="ddlLead" runat="server" /></label>
        </div>
        <div class="row">
            <label>First name <asp:TextBox ID="txtFirst" runat="server" MaxLength="30" /></label>
            <label>Last name <asp:TextBox ID="txtLast" runat="server" MaxLength="30" /></label>
        </div>
        <div class="row">
            <label>Username <asp:TextBox ID="txtUsername" runat="server" MaxLength="30" /></label>
            <label>Password <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" MaxLength="30" /></label>
        </div>
        <label>Email <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" MaxLength="100" /></label>
        <div class="row">
            <label>Phone (optional) <asp:TextBox ID="txtPhone" runat="server" MaxLength="15" /></label>
            <label>Date of birth (optional) <asp:TextBox ID="txtDob" runat="server" TextMode="Date" /></label>
        </div>
        <div class="row">
            <label>Address (optional) <asp:TextBox ID="txtAddress" runat="server" MaxLength="150" /></label>
            <label>Preferred language (optional)
                <asp:DropDownList ID="ddlLanguage" runat="server">
                    <asp:ListItem Value="">Choose...</asp:ListItem>
                    <asp:ListItem>English</asp:ListItem><asp:ListItem>Arabic</asp:ListItem><asp:ListItem>French</asp:ListItem>
                    <asp:ListItem>German</asp:ListItem><asp:ListItem>Spanish</asp:ListItem>
                </asp:DropDownList>
            </label>
        </div>
        <p class="actions"><asp:Button ID="btnCreate" runat="server" Text="Create account" CssClass="button" OnClick="btnCreate_Click" /></p>
    </div>
</asp:Content>
