using System;
using System.Data;
using System.Web;

namespace Mintor.Staff
{
    public partial class Home : StaffPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            DataTable t = Db.Query("SELECT * FROM dbo.h_StaffProfile(@id)", Db.P("@id", CurrentUser.Id));
            if (t.Rows.Count == 0) { Master.ShowError("We couldn't load your profile. Log out and log in again."); return; }
            DataRow r = t.Rows[0];

            lblName.Text = HttpUtility.HtmlEncode(r["full_name"]);
            lblRole.Text = CurrentUser.IsAdmin ? "Admin" : HttpUtility.HtmlEncode(r["role_name"]);

            // Only a Support Agent has a Team Lead (stored in h_AgentTeamLead).
            if ((string)r["role_name"] == "Support Agent" && !CurrentUser.IsAdmin)
            {
                pnlLead.Visible = true;
                lblLead.Text = r["team_lead_name"] == DBNull.Value
                    ? "Not assigned yet. Ask a Team Lead to assign you."
                    : HttpUtility.HtmlEncode(r["team_lead_name"]);
            }
        }
    }
}
