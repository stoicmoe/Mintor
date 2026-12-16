<%@ Page Title="Register as a student" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="RegisterStudent.aspx.cs" Inherits="Mintor.Account.RegisterStudent" %>
<%@ MasterType VirtualPath="~/Site.Master" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card narrow">
    <h1>Register as a student</h1>
    <div class="form">
        <label>First name</label>
        <asp:TextBox ID="txtFirst" runat="server" MaxLength="30" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFirst" CssClass="val" Display="Dynamic" ErrorMessage="Enter your first name." />

        <label>Last name</label>
        <asp:TextBox ID="txtLast" runat="server" MaxLength="30" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtLast" CssClass="val" Display="Dynamic" ErrorMessage="Enter your last name." />

        <label>Username</label>
        <asp:TextBox ID="txtUsername" runat="server" MaxLength="30" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername" CssClass="val" Display="Dynamic" ErrorMessage="Choose a username." />

        <label>Password</label>
        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" MaxLength="30" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword" CssClass="val" Display="Dynamic" ErrorMessage="Choose a password." />

        <label>Repeat password</label>
        <asp:TextBox ID="txtPassword2" runat="server" TextMode="Password" MaxLength="30" />
        <asp:CompareValidator runat="server" ControlToValidate="txtPassword2" ControlToCompare="txtPassword" CssClass="val" Display="Dynamic" ErrorMessage="The two passwords don't match. Type the same password twice." />

        <label>Email</label>
        <asp:TextBox ID="txtEmail" runat="server" MaxLength="100" TextMode="Email" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" CssClass="val" Display="Dynamic" ErrorMessage="Enter your email." />
        <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail" CssClass="val" Display="Dynamic" ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ErrorMessage="Enter an email like name@example.com." />

        <label>Phone (optional)</label>
        <asp:TextBox ID="txtPhone" runat="server" MaxLength="15" />
        <asp:RegularExpressionValidator runat="server" ControlToValidate="txtPhone" CssClass="val" Display="Dynamic" ValidationExpression="^\+?[0-9]{7,14}$" ErrorMessage="Use digits only, 7 to 14 of them, with an optional + at the start." />

        <label>Address (optional)</label>
        <asp:TextBox ID="txtAddress" runat="server" MaxLength="150" />

        <label>Date of birth (optional)</label>
        <asp:TextBox ID="txtDob" runat="server" TextMode="Date" />
        <asp:CustomValidator ID="cvDob" runat="server" ControlToValidate="txtDob" CssClass="val" Display="Dynamic" OnServerValidate="cvDob_ServerValidate" ErrorMessage="Enter a real date before today." />

        <label>Preferred language (optional)</label>
        <asp:DropDownList ID="ddlLanguage" runat="server">
            <asp:ListItem Value="">Choose...</asp:ListItem>
            <asp:ListItem>English</asp:ListItem>
            <asp:ListItem>Arabic</asp:ListItem>
            <asp:ListItem>French</asp:ListItem>
            <asp:ListItem>German</asp:ListItem>
            <asp:ListItem>Spanish</asp:ListItem>
        </asp:DropDownList>

        <label>Grade level (optional)</label>
        <asp:TextBox ID="txtGrade" runat="server" MaxLength="30" placeholder="e.g. Grade 11, Year 2 university" />

        <label>Academic interest (optional)</label>
        <asp:TextBox ID="txtInterest" runat="server" MaxLength="100" placeholder="e.g. Mathematics, Physics" />

        <asp:Button ID="btnRegister" runat="server" Text="Create my account" CssClass="button wide" OnClick="btnRegister_Click" />
        <p class="muted">Already have an account? <asp:HyperLink runat="server" NavigateUrl="~/Account/Login.aspx" Text="Log in" /></p>
    </div>
    </div>
</asp:Content>
