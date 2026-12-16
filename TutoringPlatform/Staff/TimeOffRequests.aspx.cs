using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web.UI.WebControls;

namespace Mintor.Staff
{
    public partial class TimeOffRequests : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.TeamLead();
            if (!IsPostBack)
                Bind(rptRequests, Db.Query("SELECT * FROM PendingTimeOffRequests ORDER BY start_date, request_id"), pEmpty);
        }

        protected DataTable Affected(object tutorId, object from, object to)
        {
            return Db.Query(
                "SELECT s.*, (SELECT COUNT(*) FROM Tutor AS t WHERE t.UserID <> @id AND dbo.helper_IsEligibleSubstitute(t.UserID, s.session_id) = 1) AS substitutes " +
                "FROM dbo.My_Schedule(@id, @from, @to) AS s WHERE s.status = 'Scheduled' ORDER BY s.scheduled_start_time",
                "@id", tutorId, "@from", from, "@to", to);
        }

        private DataRow Find(string id)
        {
            DataRow r = Db.QueryRow("SELECT * FROM PendingTimeOffRequests WHERE request_id = @id", "@id", int.Parse(id));
            if (r == null) FailAndGo("This request was already reviewed. The list below is up to date.", "TimeOffRequests.aspx");
            return r;
        }

        protected void rptRequests_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            DataRow r = Find((string)e.CommandArgument);
            bool approve = e.CommandName == "Approved";
            DataRow[] sessions = Affected(r["tutor_id"], r["start_date"], r["end_date"]).Rows.Cast<DataRow>().ToArray();
            int cancelled = sessions.Count(s => (int)s["substitutes"] == 0);
            ucConfirm.Ask((approve ? "Approve" : "Reject") + " the time off of " + r["tutor_name"] + "?",
                approve ? "Approve time off" : "Reject time off", e.CommandName + "|" + r["request_id"],
                approve
                    ? (sessions.Length == 0 ? "No session is affected." : Fmt.Count(sessions.Length - cancelled, "session goes", "sessions go") + " to a substitute, and " + Fmt.Count(cancelled, "session is", "sessions are") + " cancelled with refunds.")
                    : r["tutor_name"] + " keeps teaching all " + Fmt.Count(sessions.Length, "session", "sessions") + " in the period.",
                "This decision cannot be changed later.");
            pnlList.Visible = false;
        }

        protected void ucConfirm_Cancelled(object sender, EventArgs e) { pnlList.Visible = true; }

        protected void ucConfirm_Confirmed(object sender, EventArgs e)
        {
            pnlList.Visible = true;
            string[] parts = ucConfirm.Argument.Split('|');
            DataRow r = Find(parts[1]);

            // Read the affected sessions and their refunds BEFORE the decision (see h_TimeOffSessionOutcome).
            var before = new Dictionary<int, decimal>();
            foreach (DataRow s in Affected(r["tutor_id"], r["start_date"], r["end_date"]).Rows)
            {
                int id = (int)s["session_id"];
                before[id] = (decimal)Db.QueryValue("SELECT total_refunds FROM dbo.h_TimeOffSessionOutcome(@id)", "@id", id);
            }

            DbResult result = Db.ExecProc("Review_Time_Off", "@request_id", r["request_id"], "@team_lead_id", UserId, "@decision", parts[0]);
            if (!result.Ok) { Fail(result); return; }
            if (parts[0] == "Rejected") Success("The time off of " + r["tutor_name"] + " was rejected. Their sessions stay as they are.", "TimeOffRequests.aspx");

            var lines = new List<string>();
            foreach (var pair in before)
            {
                DataRow o = Db.QueryRow("SELECT * FROM dbo.h_TimeOffSessionOutcome(@id)", "@id", pair.Key);
                lines.Add(o["course_name"] + " on " + Fmt.When(o["scheduled_start_time"]) + (
                    "Cancelled".Equals(o["status"])
                        ? " was cancelled and " + Fmt.Money((decimal)o["total_refunds"] - pair.Value) + " was refunded"
                        : " now goes to " + o["delivering_tutor_name"]));
            }
            Success("The time off of " + r["tutor_name"] + " is approved. " +
                (lines.Count == 0 ? "No session was affected." : string.Join(". ", lines) + "."), "TimeOffRequests.aspx");
        }
    }
}
