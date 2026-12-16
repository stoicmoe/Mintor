using System;
using System.Collections.Generic;
using System.Web.UI;

namespace Mintor.Shared
{
    public partial class ConfirmStep : UserControl
    {
        public event EventHandler Confirmed;
        public event EventHandler Cancelled;

        // What the page needs between Ask and Confirm, e.g. a session ID.
        // Kept in ViewState, which ASP.NET signs, so the browser cannot change it.
        public string Argument
        {
            get { return ViewState["Arg"] as string; }
            private set { ViewState["Arg"] = value; }
        }

        public void Ask(string title, string button, string argument, params string[] effects)
        {
            litTitle.Text = title;
            btnConfirm.Text = button;
            Argument = argument;
            rptEffects.DataSource = effects;
            rptEffects.DataBind();
            pnl.Visible = true;

            // A one-time ticket for this confirm. It is used up when Confirm is pressed, so
            // reloading the page (or Back + resend) cannot run the same action a second time.
            string token = Guid.NewGuid().ToString("N");
            ViewState["Token"] = token;
            Tokens().Add(token);
        }

        public void Hide() { pnl.Visible = false; }

        protected void btnConfirm_Click(object sender, EventArgs e)
        {
            Hide();
            string token = ViewState["Token"] as string;
            if (token == null || !Tokens().Remove(token))
            {
                // Already confirmed once: this is a repeated form post. Just show the page fresh.
                Response.Redirect(Request.RawUrl, true);
                return;
            }
            if (Confirmed != null) Confirmed(this, EventArgs.Empty);
        }

        HashSet<string> Tokens()
        {
            var set = Session["ConfirmTokens"] as HashSet<string>;
            if (set == null) Session["ConfirmTokens"] = set = new HashSet<string>();
            return set;
        }

        protected void btnBack_Click(object sender, EventArgs e)
        {
            Hide();
            if (Cancelled != null) Cancelled(this, EventArgs.Empty);
        }
    }
}
