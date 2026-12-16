using System;
using System.IO;
using System.Web;
using System.Web.SessionState;

namespace Mintor.Shared
{
    public class Avatar : IHttpHandler, IReadOnlySessionState
    {
        public bool IsReusable { get { return true; } }

        public void ProcessRequest(HttpContext context)
        {
            int id;
            if (context.Session["UserId"] == null || !int.TryParse(context.Request.QueryString["id"], out id))
            {
                context.Response.StatusCode = 404;
                return;
            }

            string path = ProfilePicture.PathOf(ProfilePicture.FileOf(id));
            if (path == null || !File.Exists(path))
            {
                context.Response.StatusCode = 404;
                return;
            }

            context.Response.ContentType = "image/png";
            context.Response.AddHeader("X-Content-Type-Options", "nosniff");
            context.Response.Cache.SetCacheability(HttpCacheability.Private);
            context.Response.Cache.SetMaxAge(TimeSpan.FromDays(30));
            context.Response.TransmitFile(path);
        }
    }
}
