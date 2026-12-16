<%@ Page Language="C#" AutoEventWireup="false" EnableSessionState="false" EnableViewState="false" %>
<%-- No master page, no code-behind, no database: this page must work even when the rest of the site is broken. --%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Something went wrong</title>
    <link href="Content/Site.css" rel="stylesheet" />
</head>
<body class="guest">
    <main class="content">
        <div class="card narrow center">
            <h1>Something went wrong</h1>
            <p>Nothing was saved. Go back and try again, and contact support if it keeps happening.</p>
            <p class="actions"><a class="button" href="Default.aspx">Back to the start page</a></p>
        </div>
    </main>
</body>
</html>
