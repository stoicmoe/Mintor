<%@ Page Title="My account" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MyAccount.aspx.cs" Inherits="Mintor.Account.MyAccount" %>
<%@ MasterType VirtualPath="~/Site.Master" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <h1>My account</h1>
    <div class="card photo-card">
        <div class="photo-big">
            <asp:Image ID="imgPhoto" runat="server" AlternateText="Your profile picture" />
            <asp:Literal ID="litPhotoInitials" runat="server" Mode="Encode" />
        </div>
        <div class="photo-form">
            <h2>Profile picture</h2>
            <p class="hint">A JPG, PNG or GIF up to 3 MB. We crop it to a square.</p>
            <asp:FileUpload ID="filPhoto" runat="server" accept="image/png,image/jpeg,image/gif" />
            <div class="actions">
                <asp:Button ID="btnPhoto" runat="server" Text="Upload picture" CssClass="button" CausesValidation="false" OnClick="btnPhoto_Click" />
                <asp:Button ID="btnRemovePhoto" runat="server" Text="Remove picture" CssClass="button plain" CausesValidation="false" OnClick="btnRemovePhoto_Click" />
            </div>
        </div>
    </div>
    <div class="cards">
        <div class="card">
            <h2>Change password</h2>
            <div class="form">
                <label>Current password</label>
                <asp:TextBox ID="txtOld" runat="server" TextMode="Password" MaxLength="30" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtOld" ValidationGroup="pw" CssClass="val" Display="Dynamic" ErrorMessage="Enter your current password." />

                <label>New password</label>
                <asp:TextBox ID="txtNew" runat="server" TextMode="Password" MaxLength="30" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtNew" ValidationGroup="pw" CssClass="val" Display="Dynamic" ErrorMessage="Enter a new password." />
                <asp:CompareValidator runat="server" ControlToValidate="txtNew" ControlToCompare="txtOld" Operator="NotEqual" ValidationGroup="pw" CssClass="val" Display="Dynamic" ErrorMessage="The new password must be different from the current one." />

                <label>Repeat new password</label>
                <asp:TextBox ID="txtNew2" runat="server" TextMode="Password" MaxLength="30" />
                <asp:CompareValidator runat="server" ControlToValidate="txtNew2" ControlToCompare="txtNew" ValidationGroup="pw" CssClass="val" Display="Dynamic" ErrorMessage="The two new passwords don't match. Type the same password twice." />

                <asp:Button ID="btnPassword" runat="server" Text="Change password" CssClass="button" ValidationGroup="pw" OnClick="btnPassword_Click" />
            </div>
        </div>

        <div class="card">
            <h2>Phone numbers</h2>
            <asp:Repeater ID="rptPhones" runat="server">
                <HeaderTemplate><ul class="plain"></HeaderTemplate>
                <ItemTemplate><li><%# Server.HtmlEncode(Convert.ToString(Eval("phone_number"))) %></li></ItemTemplate>
                <FooterTemplate></ul></FooterTemplate>
            </asp:Repeater>
            <asp:Label ID="lblNoPhones" runat="server" CssClass="muted" Text="No phone numbers yet." Visible="false" />
            <div class="form">
                <label>Add a phone number</label>
                <asp:TextBox ID="txtPhone" runat="server" MaxLength="15" placeholder="e.g. +201001234567" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPhone" ValidationGroup="ph" CssClass="val" Display="Dynamic" ErrorMessage="Enter a phone number." />
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtPhone" ValidationGroup="ph" CssClass="val" Display="Dynamic" ValidationExpression="^\+?[0-9]{7,14}$" ErrorMessage="Use digits only, 7 to 14 of them, with an optional + at the start." />
                <asp:Button ID="btnPhone" runat="server" Text="Add phone number" CssClass="button" ValidationGroup="ph" OnClick="btnPhone_Click" />
            </div>
        </div>
    </div>
</asp:Content>
