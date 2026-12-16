<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="DocumentUpload.ascx.cs" Inherits="Mintor.Shared.DocumentUpload" %>
<label>File (PDF, PNG or JPG, up to 5 MB) <asp:FileUpload ID="filFile" runat="server" accept=".pdf,.png,.jpg,.jpeg" /></label>
<label>Short description (optional) <asp:TextBox ID="txtDescription" runat="server" MaxLength="255" /></label>
