using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web.UI.WebControls;

namespace Mintor.Staff
{
    public partial class Users : AppPage
    {
        protected static bool IsStaff(object role) { return "Support Agent".Equals(role) || "Team Lead".Equals(role); }

        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.TeamLead();
            if (!IsPostBack) Show();
        }

        private void Show()
        {
            Bind(rptUsers, Db.Query("SELECT * FROM allUserProfiles WHERE (@role = '' OR role = @role) AND (@status = '' OR account_status = @status) ORDER BY full_name",
                "@role", ddlRole.SelectedValue, "@status", ddlStatus.SelectedValue), pEmpty);
        }

        protected void Filter_Changed(object sender, EventArgs e) { Show(); }

        private DataRow FindUser(string id)
        {
            DataRow u = Db.QueryRow("SELECT * FROM allUserProfiles WHERE user_id = @id", "@id", int.Parse(id));
            if (u == null) FailAndGo("This user no longer exists.", "Users.aspx");
            return u;
        }

        protected void rptUsers_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            DataRow u = FindUser((string)e.CommandArgument);
            if (e.CommandName == "Reactivate")
            {
                DbResult r = Db.ExecProc("Reactivate_Account", "@user_id", u["user_id"], "@team_lead_id", UserId);
                if (r.Ok) Success(u["full_name"] + " is active again. Cancelled sessions and bookings are not restored.", "Users.aspx");
                Fail(r);
                return;
            }

            DataRow[] sessions = Db.Query("SELECT * FROM dbo.h_SuspensionPreview(@id) ORDER BY scheduled_start_time", "@id", u["user_id"]).Rows.Cast<DataRow>().ToArray();
            var effects = new List<string> { u["full_name"] + " can no longer log in." };
            foreach (DataRow s in sessions)
                effects.Add(s["course_name"] + " on " + Fmt.When(s["scheduled_start_time"]) + ": " +
                    ((bool)s["session_will_be_cancelled"] ? "the session is cancelled for everyone" : "their booking is cancelled") +
                    ((int)s["bookings_to_refund"] > 0 ? ", " + Fmt.Count((int)s["bookings_to_refund"], "student is", "students are") + " refunded " + Fmt.Money(s["refund_total"]) + "." : "."));
            effects.Add(sessions.Length == 0 ? "They have no upcoming session, so nothing is cancelled."
                : "In total " + Fmt.Money(sessions.Sum(s => (decimal)s["refund_total"])) + " is refunded.");
            ucConfirm.Ask("Suspend " + u["full_name"] + "?", "Suspend account", u["user_id"].ToString(), effects.ToArray());
            pnlList.Visible = false;
        }

        protected void ucConfirm_Cancelled(object sender, EventArgs e) { pnlList.Visible = true; }

        protected void ucConfirm_Confirmed(object sender, EventArgs e)
        {
            pnlList.Visible = true;
            DataRow u = FindUser(ucConfirm.Argument);
            DbResult r = Db.ExecProc("Suspend_Account", "@user_id", u["user_id"], "@team_lead_id", UserId);
            if (r.Ok) Success(u["full_name"] + " is suspended. Their upcoming sessions and bookings were cancelled and refunded.", "Users.aspx");
            Fail(r);
        }
    }
}
