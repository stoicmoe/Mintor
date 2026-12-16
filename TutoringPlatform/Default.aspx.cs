using System;
using System.Web.UI;

namespace Mintor
{
    public partial class _Default : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (CurrentUser.IsSignedIn)
                Response.Redirect("~/" + CurrentUser.Type + "/Home.aspx");
        }
    }
}
