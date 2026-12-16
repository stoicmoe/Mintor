<%@ Page Title="Register as a tutor" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="RegisterTutor.aspx.cs" Inherits="Mintor.Account.RegisterTutor" %>
<%@ MasterType VirtualPath="~/Site.Master" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card narrow">
    <h1>Register as a tutor</h1>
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

        <label>Years of experience</label>
        <asp:TextBox ID="txtYears" runat="server" TextMode="Number" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtYears" CssClass="val" Display="Dynamic" ErrorMessage="Enter your years of experience (0 if you are new)." />
        <asp:RangeValidator runat="server" ControlToValidate="txtYears" Type="Integer" MinimumValue="0" MaximumValue="80" CssClass="val" Display="Dynamic" ErrorMessage="Years of experience must be a whole number from 0 to 80." />

        <label>Default hourly rate</label>
        <asp:TextBox ID="txtRate" runat="server" placeholder="e.g. 150.00" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtRate" CssClass="val" Display="Dynamic" ErrorMessage="Enter your hourly rate." />
        <asp:RangeValidator runat="server" ControlToValidate="txtRate" Type="Currency" MinimumValue="0.01" MaximumValue="99999999.99" CssClass="val" Display="Dynamic" ErrorMessage="The hourly rate must be a number above 0.00, like 150.00." />

        <asp:Button ID="btnRegister" runat="server" Text="Create my account" CssClass="button wide" OnClick="btnRegister_Click" />
        <p class="muted">Already have an account? <asp:HyperLink runat="server" NavigateUrl="~/Account/Login.aspx" Text="Log in" /></p>
    </div>
    </div>
</asp:Content>
