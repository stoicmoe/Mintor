using System;
using System.Data;
using System.Globalization;
using Mintor.Shared;

namespace Mintor.Tutor
{
    public partial class MySchedule : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Tutor();
            if (IsPostBack) return;

            DataTable actions = Db.Query("SELECT * FROM dbo.h_MyScheduleActions(@id, '2000-01-01', @today) WHERE needed_action IN ('Mark attendance', 'Complete') ORDER BY scheduled_start_time",
                "@id", UserId, "@today", DateTime.Today);
            Bind(rptActions, actions, null);
            pnlActions.Visible = actions.Rows.Count > 0;

            DateTime from = DateTime.Today, to = from.AddDays(14), asked;
            if (DateTime.TryParseExact(Request.QueryString["to"], "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out asked) && asked > to && asked.Year < 2100) to = asked;
            txtFrom.Text = IsoDate(from);
            txtTo.Text = IsoDate(to);
            ShowSessions(from, to);
        }

        protected void btnShow_Click(object sender, EventArgs e)
        {
            DateTime from, to;
            if (!TryDate(txtFrom, out from) || !TryDate(txtTo, out to)) { Fail("Choose a start date and an end date."); return; }
            if (to < from) { Fail("The period ends before it starts. Choose an end date on or after " + Fmt.Day(from) + "."); return; }
            ShowSessions(from, to);
        }

        private void ShowSessions(DateTime from, DateTime to)
        {
            Bind(rptSessions, Db.Query("SELECT * FROM dbo.h_MyScheduleActions(@id, @from, @to) ORDER BY scheduled_start_time", "@id", UserId, "@from", from, "@to", to), pEmpty);
        }

        protected static bool IsUpcoming(DataRowView s) { return "Scheduled".Equals(s["status"]) && (DateTime)s["scheduled_start_time"] > DateTime.Now; }

        protected static bool HasStarted(DataRowView s) { return !"Cancelled".Equals(s["status"]) && !IsUpcoming(s) && (int)s["booked_count"] > 0; }

        protected static string ActionText(DataRowView s)
        {
            switch ((string)s["needed_action"])
            {
                case "Mark attendance": return "Mark attendance for " + Fmt.Count((int)s["unmarked_count"], "student", "students") + ", then complete";
                case "Complete": return "Attendance is marked, complete the session";
                case "Wait for the end": return "Complete it after " + Fmt.Time(s["end_time"]);
                case "No bookings": return "Nobody booked, nothing to do";
                default: return "";
            }
        }
    }
}
