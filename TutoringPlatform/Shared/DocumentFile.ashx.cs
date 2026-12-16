using System;
using System.Data;
using System.IO;
using System.Web;
using System.Web.SessionState;

namespace Mintor.Shared
{
    public class DocumentFile : IHttpHandler, IReadOnlySessionState
    {
        public bool IsReusable { get { return true; } }

        public void ProcessRequest(HttpContext context)
        {
            if (context.Session["UserId"] == null)
            {
                context.Response.Redirect("~/Account/Login.aspx?reason=signin", true);
                return;
            }

            int id;
            int.TryParse(context.Request.QueryString["id"], out id);
            DataRow document = Db.QueryRow("SELECT * FROM dbo.h_DocumentFile(@user, @id)",
                "@user", context.Session["UserId"], "@id", id);
            string path = document == null ? null : DocumentUpload.PathOf((string)document["storage_location"]);

            if (path == null || !File.Exists(path))
            {
                context.Response.ContentType = "text/html";
                context.Response.Write("<!DOCTYPE html><title>File not available</title><p>"
                    + (document == null ? "You cannot open this document. Go back and choose one from your list."
                                        : "This file is not stored on this server. Ask the person who sent it to upload it again.")
                    + "</p>");
                return;
            }

            string name = (string)document["file_name"];
            context.Response.ContentType = MimeMapping.GetMimeMapping(path);
            context.Response.AddHeader("X-Content-Type-Options", "nosniff");
            context.Response.AddHeader("Content-Disposition", "inline; filename*=UTF-8''" + Uri.EscapeDataString(name));
            context.Response.TransmitFile(path);
        }
    }
}
