using System;
using System.Web;
using System.Web.UI;

namespace Mintor
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Flash"] != null)
            {
                ShowBanner((string)Session["Flash"], (bool)Session["FlashOk"]);
                Session.Remove("Flash");
                Session.Remove("FlashOk");
            }

            if (!CurrentUser.IsSignedIn) return;
            pnlSide.Visible = true;
            pnlTop.Visible = false;

            string name = CurrentUser.Name ?? "";
            litName.Text = name;
            litInitials.Text = Initials(name);
            string photo = ProfilePicture.UrlOf(CurrentUser.Id);
            if (photo != null)
            {
                imgAvatar.ImageUrl = photo;
                imgAvatar.Visible = true;
                litInitials.Visible = false;
            }
            litRole.Text = CurrentUser.Type == "Staff"
                ? (CurrentUser.IsAdmin ? "Admin" : CurrentUser.StaffRole == "TeamLead" ? "Team Lead" : "Support Agent")
                : CurrentUser.IsPeerTutor ? "Peer tutor, " + CurrentUser.Type.ToLowerInvariant() + " view" : CurrentUser.Type;

            if (CurrentUser.IsPeerTutor)
            {
                btnSwitch.Visible = true;
                btnSwitch.Text = CurrentUser.Type == "Student" ? "⇄ Switch to tutor view" : "⇄ Switch to student view";
            }

            string here = Request.Path;
            foreach (var link in SiteMenu.For(CurrentUser.Type, CurrentUser.StaffRole))
            {
                string url = ResolveUrl(link.Url);
                bool active = string.Equals(url, here, StringComparison.OrdinalIgnoreCase);
                phMenu.Controls.Add(new LiteralControl(
                    "<a class=\"nav-link" + (active ? " active" : "") + "\" href=\"" + HttpUtility.HtmlAttributeEncode(url) + "\">" +
                    HttpUtility.HtmlEncode(link.Text) + "</a>"));
            }
        }

        static string Initials(string name)
        {
            string s = "";
            foreach (string part in name.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries))
                if (s.Length < 2) s += char.ToUpperInvariant(part[0]);
            return s;
        }

        public void ShowBanner(string text, bool ok)
        {
            pnlBanner.Visible = true;
            pnlBanner.CssClass = ok ? "banner ok" : "banner error";
            lblBanner.Text = HttpUtility.HtmlEncode(text);
        }

        public void ShowResult(DbResult r, string successMessage) => ShowBanner(r.Success ? successMessage : r.Message, r.Success);

        public void ShowError(string message) => ShowBanner(message, false);

        protected void btnSwitch_Click(object sender, EventArgs e)
        {
            string type = CurrentUser.Type == "Student" ? "Tutor" : "Student";
            CurrentUser.SwitchType(type);
            Response.Redirect("~/" + type + "/Home.aspx");
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            CurrentUser.SignOut();
            Response.Redirect("~/Default.aspx");
        }
    }
}
