<%@ Page Title="Register" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
    <div class="card narrow">
        <h1>Create an account</h1>
        <p class="hint">Who are you joining as?</p>
        <div class="pick">
            <a class="pick-item" href="RegisterStudent.aspx"><strong>Student</strong><span>Book sessions and pay from your wallet</span></a>
            <a class="pick-item" href="RegisterTutor.aspx"><strong>Tutor</strong><span>Teach courses on your own hours</span></a>
        </div>
        <p class="hint">Staff accounts are made by the admin. Already have one? <a href="Login.aspx">Log in</a>.</p>
    </div>
</asp:Content>
