<%@ Page Title="Welcome" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="Mintor._Default" %>
<%@ MasterType VirtualPath="~/Site.Master" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <section class="splash">
        <div class="splash-mark">
            <svg viewBox="0 0 32 32" fill="none" aria-hidden="true">
                <path class="stem" d="M16 25.5V14"/>
                <path class="leaf leaf-l" d="M16 18.5c-5.2 0-8.2-3-8.2-8.2 5.2 0 8.2 3 8.2 8.2z"/>
                <path class="leaf leaf-r" d="M16 14.5c0-4.6 2.8-7.6 7.8-7.6 0 4.6-2.8 7.6-7.8 7.6z"/>
            </svg>
        </div>
        <h1>Min<span class="grad">tor</span></h1>
        <p class="splash-sub">Learn anything, one session at a time.</p>
        <div class="splash-actions">
            <asp:HyperLink runat="server" CssClass="button big shine" NavigateUrl="~/Account/Login.aspx" Text="Log in" />
            <asp:HyperLink runat="server" CssClass="button big plain" NavigateUrl="~/Account/Register.aspx" Text="Register" />
        </div>
    </section>
</asp:Content>
