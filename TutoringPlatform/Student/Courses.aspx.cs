using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web.UI.WebControls;
using Mintor.Shared;

namespace Mintor.Student
{
    public partial class Courses : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Student();
            if (IsPostBack) return;
            FillPicker(ddlSubject, Db.Query("SELECT DISTINCT subject_category FROM CourseCatalog ORDER BY subject_category"), "subject_category", r => (string)r[0], "All subjects");
            ShowCatalog();
        }

        private void ShowCatalog()
        {
            rptCourses.DataSource = Db.Query(
                "SELECT c.*, m.enrollment_status FROM CourseCatalog AS c " +
                "LEFT JOIN dbo.My_Learning_Summary(@id) AS m ON m.course_id = c.course_id " +
                "WHERE @subject = '' OR c.subject_category = @subject ORDER BY c.course_name, c.[language]", "@id", UserId, "@subject", ddlSubject.SelectedValue);
            rptCourses.DataBind();
        }

        protected void ddlSubject_Changed(object sender, EventArgs e) { ShowCatalog(); }

        private static string NameOf(int course) { return (string)Db.QueryValue("SELECT course_name FROM CourseCatalog WHERE course_id = @id", "@id", course); }

        private DataRow[] BookingsIn(int course)
        {
            return Db.Query("SELECT * FROM dbo.h_MyUpcomingBookings(@id) WHERE course_id = @course ORDER BY scheduled_start_time", "@id", UserId, "@course", course).Rows.Cast<DataRow>().ToArray();
        }

        protected void rptCourses_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int course = int.Parse((string)e.CommandArgument);
            if (e.CommandName == "Enroll")
            {
                DbResult result = Db.ExecProc("Enroll_In_Course", "@student_id", UserId, "@course_id", course);
                if (result.Ok) Success("You are enrolled in " + NameOf(course) + ". Find a tutor to book your first session.", "Courses.aspx");
                Fail(result);
                return;
            }

            DataRow[] bookings = BookingsIn(course);
            var effects = new List<string>();
            foreach (DataRow b in bookings)
                effects.Add("Your booking with " + b["tutor_name"] + " on " + Fmt.When(b["scheduled_start_time"]) + " is cancelled and " + Fmt.Money(b["refund_amount"]) + " is refunded.");
            effects.Add(bookings.Length == 0
                ? "You have no upcoming booking in this course, so nothing is refunded."
                : "In total, " + Fmt.Money(bookings.Sum(b => (decimal)b["refund_amount"])) + " goes back to your wallet.");
            effects.Add("Your progress is kept in case you enroll again.");
            ucConfirm.Ask("Withdraw from " + NameOf(course) + "?", "Withdraw", course.ToString(), effects.ToArray());
            pnlCatalog.Visible = false;
        }

        protected void ucConfirm_Cancelled(object sender, EventArgs e) { pnlCatalog.Visible = true; }

        protected void ucConfirm_Confirmed(object sender, EventArgs e)
        {
            pnlCatalog.Visible = true;
            int course = int.Parse(ucConfirm.Argument);
            DataRow[] bookings = BookingsIn(course);
            DbResult result = Db.ExecProc("Withdraw_From_Course", "@student_id", UserId, "@course_id", course);
            if (result.Ok)
                Success("You withdrew from " + NameOf(course) + ". " + (bookings.Length == 0 ? "You had no upcoming booking in it."
                    : Fmt.Count(bookings.Length, "booking was", "bookings were") + " cancelled and " + Fmt.Money(bookings.Sum(b => (decimal)b["refund_amount"])) + " was refunded to your wallet."), "Courses.aspx");
            Fail(result);
        }
    }
}
