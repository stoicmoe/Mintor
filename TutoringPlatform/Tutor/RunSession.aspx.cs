using System;
using System.Data;
using System.Linq;
using System.Web.UI.WebControls;
using Mintor.Shared;

namespace Mintor.Tutor
{
    public partial class RunSession : AppPage
    {
        private DataRow session;

        private int SessionId { get { return (int)session["session_id"]; } }
        private bool HasEnded { get { return (DateTime)session["end_time"] <= DateTime.Now; } }

        protected bool CanMark { get { return "Scheduled".Equals(session["status"]) && (DateTime)session["scheduled_start_time"] <= DateTime.Now; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Tutor();
            session = Db.QueryRow("SELECT * FROM dbo.h_MyScheduleActions(@id, '2000-01-01', '2100-12-31') WHERE session_id = @session", "@id", UserId, "@session", QueryId("session"));
            if (session == null) FailAndGo("You do not deliver this session. Choose one from your schedule.", "MySchedule.aspx");
            if (!IsPostBack) ShowSession();
        }

        private DataRow[] Bookings()
        {
            return Db.Query("SELECT * FROM dbo.h_SessionBookings(@id, @session) ORDER BY student_name", "@id", UserId, "@session", SessionId).Rows.Cast<DataRow>().ToArray();
        }

        private void ShowSession()
        {
            litCourse.Text = (string)session["course_name"];
            litWhen.Text = Fmt.When(session["scheduled_start_time"]) + " to " + Fmt.Time(session["end_time"]) + ", " + session["session_type"];
            lblStatus.Text = (string)session["status"];
            lblStatus.CssClass = Fmt.Badge(session["status"]);

            DataRow[] bookings = Bookings();
            rptStudents.Visible = bookings.Length > 0;
            pEmpty.Visible = bookings.Length == 0;
            if (bookings.Length > 0)
            {
                rptStudents.DataSource = bookings.CopyToDataTable();
                rptStudents.DataBind();
            }

            pnlButtons.Visible = CanMark && bookings.Length > 0;
            btnComplete.Visible = HasEnded;
            litHint.Text = HasEnded ? "Completing the session also saves the attendance you chose above." : "You can complete the session after it ends at " + Fmt.Time(session["end_time"]) + ".";

            if ("Completed".Equals(session["status"]))
            {
                decimal released = Released(bookings);
                pnlSummary.Visible = true;
                litReleased.Text = Fmt.Money(released);
                litNet.Text = Fmt.Money(Net(released));
                litRefunded.Text = Fmt.Money(bookings.Where(b => "Excused".Equals(b["attendance_status"])).Sum(b => Amount(b, "payment_amount") - Amount(b, "outstanding")));
            }
        }

        private static decimal Amount(DataRow booking, string column) { return booking[column] == DBNull.Value ? 0 : (decimal)booking[column]; }

        private static decimal Released(DataRow[] bookings)
        {
            return bookings.Where(b => "Attended".Equals(b["attendance_status"]) || "Absent".Equals(b["attendance_status"])).Sum(b => Amount(b, "payment_amount"));
        }

        private static decimal Net(decimal gross) { return gross - Math.Round(gross * 0.15m, 2, MidpointRounding.AwayFromZero); }

        private bool SaveAttendance()
        {
            DataRow[] bookings = Bookings();
            foreach (RepeaterItem item in rptStudents.Items)
            {
                int student = int.Parse(((HiddenField)item.FindControl("hidStudent")).Value);
                string chosen = ((RadioButtonList)item.FindControl("rblAttendance")).SelectedValue;
                DataRow booking = bookings.FirstOrDefault(b => (int)b["student_id"] == student);
                if (chosen == "" || (booking != null && chosen.Equals(booking["attendance_status"]))) continue;

                DbResult result = Db.ExecProc("Mark_Attendance", "@session_id", SessionId, "@tutor_id", UserId, "@student_id", student, "@attendance_status", chosen);
                if (!result.Ok) { Fail(result); return false; }
            }
            return true;
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!SaveAttendance()) return;
            int open = Bookings().Count(b => b["attendance_status"] == DBNull.Value);
            Success("Attendance saved." + (open > 0 ? " " + Fmt.Count(open, "student is", "students are") + " not marked yet." : ""), "RunSession.aspx?session=" + SessionId);
        }

        protected void btnComplete_Click(object sender, EventArgs e)
        {
            if (!SaveAttendance()) return;
            DataRow[] bookings = Bookings();
            string[] open = bookings.Where(b => b["attendance_status"] == DBNull.Value).Select(b => (string)b["student_name"]).ToArray();
            if (open.Length > 0) { Fail("Mark the attendance of " + string.Join(", ", open) + " first, then complete the session."); return; }

            decimal released = Released(bookings);
            DataRow[] excused = bookings.Where(b => "Excused".Equals(b["attendance_status"])).ToArray();
            ucConfirm.Ask("Complete this session?", "Complete session", SessionId.ToString(),
                Fmt.Count(bookings.Length - excused.Length, "student was", "students were") + " Attended or Absent: " + Fmt.Money(released) + " is released, and " + Fmt.Money(Net(released)) + " of it is yours after the 15% commission.",
                Fmt.Count(excused.Length, "student was", "students were") + " Excused: " + Fmt.Money(excused.Sum(b => Amount(b, "outstanding"))) + " is refunded.",
                "The attendance cannot be changed afterwards.");
            pnlStudents.Visible = false;
        }

        protected void ucConfirm_Cancelled(object sender, EventArgs e) { pnlStudents.Visible = true; }

        protected void ucConfirm_Confirmed(object sender, EventArgs e)
        {
            pnlStudents.Visible = true;
            decimal outstandingBefore = Bookings().Sum(b => Amount(b, "outstanding"));
            DbResult result = Db.ExecProc("Complete_Session", "@session_id", SessionId, "@tutor_id", UserId);
            if (!result.Ok) { Fail(result); return; }

            DataRow[] after = Bookings();
            decimal released = Released(after);
            Success("The session is completed. " + Fmt.Money(released) + " was released, " + Fmt.Money(Net(released)) + " of it for you after the commission. "
                + Fmt.Money(outstandingBefore - after.Sum(b => Amount(b, "outstanding"))) + " was refunded to Excused students.", "RunSession.aspx?session=" + SessionId);
        }
    }
}
