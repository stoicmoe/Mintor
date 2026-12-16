using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;

namespace Mintor.Tutor
{
    public partial class TimeOff : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Tutor();
            if (IsPostBack) return;
            txtFrom.Text = IsoDate(DateTime.Today.AddDays(7));
            txtTo.Text = IsoDate(DateTime.Today.AddDays(9));
            Bind(rptRequests, Db.Query("SELECT * FROM dbo.h_MyTimeOffRequests(@id) ORDER BY start_date DESC", "@id", UserId), pEmpty);
        }

        protected void btnPreview_Click(object sender, EventArgs e)
        {
            DateTime from, to;
            if (!TryDate(txtFrom, out from) || !TryDate(txtTo, out to)) { Fail("Choose a start date and an end date."); return; }
            if (from < DateTime.Today) { Fail("The time off must start today or later."); return; }
            if (to < from) { Fail("The period ends before it starts. Choose an end date on or after " + Fmt.Day(from) + "."); return; }
            if (txtReason.Text.Trim().Length > 255) { Fail("Shorten the reason to 255 characters."); return; }

            DataTable sessions = Db.Query("SELECT * FROM dbo.My_Schedule(@id, @from, @to) WHERE status = 'Scheduled' ORDER BY scheduled_start_time",
                "@id", UserId, "@from", from, "@to", to);
            var effects = new List<string>();
            foreach (DataRow s in sessions.Rows)
                effects.Add(s["course_name"] + " on " + Fmt.When(s["scheduled_start_time"]) + " with " + Fmt.Count((int)s["booked_count"], "student", "students") + " booked.");
            effects.Add(sessions.Rows.Count == 0
                ? "You have no session in this period, so the time off is approved at once."
                : "A Team Lead decides. If approved, these sessions go to substitutes, or are cancelled and refunded when nobody can cover them.");
            ucConfirm.Ask("Ask for time off from " + Fmt.Day(from) + " to " + Fmt.Day(to) + "?", "Send request",
                IsoDate(from) + "|" + IsoDate(to), effects.ToArray());
            pnlForm.Visible = false;
        }

        protected void ucConfirm_Cancelled(object sender, EventArgs e) { pnlForm.Visible = true; }

        protected void ucConfirm_Confirmed(object sender, EventArgs e)
        {
            pnlForm.Visible = true;
            string[] dates = ucConfirm.Argument.Split('|');
            DateTime from = DateTime.ParseExact(dates[0], "yyyy-MM-dd", CultureInfo.InvariantCulture);
            DateTime to = DateTime.ParseExact(dates[1], "yyyy-MM-dd", CultureInfo.InvariantCulture);
            string reason = txtReason.Text.Trim();
            DbResult r = Db.ExecProc("Submit_Time_Off_Request", "@tutor_id", UserId, "@start_date", from, "@end_date", to,
                "@reason", reason == "" ? null : reason);
            if (!r.Ok) { Fail(r); return; }

            object status = Db.QueryValue("SELECT TOP 1 approval_status FROM dbo.h_MyTimeOffRequests(@id) WHERE start_date = @from ORDER BY request_id DESC",
                "@id", UserId, "@from", from);
            Success("Approved".Equals(status)
                ? "Your time off from " + Fmt.Day(from) + " to " + Fmt.Day(to) + " is approved. You have no session in that period."
                : "Your request was sent to the Team Leads. Its status changes here when one of them decides.", "TimeOff.aspx");
        }
    }
}
