using System;
using System.Data;
using System.Linq;
using System.Web.UI.WebControls;
using Mintor.Shared;

namespace Mintor.Tutor
{
    public partial class CancelSession : AppPage
    {
        private DataRow session;

        private int SessionId { get { return (int)session["session_id"]; } }
        private string Name { get { return session["course_name"] + " session on " + Fmt.When(session["scheduled_start_time"]); } }

        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Tutor();
            session = Db.QueryRow("SELECT * FROM dbo.My_Schedule(@id, '2000-01-01', '2100-12-31') WHERE session_id = @session AND status = 'Scheduled' AND scheduled_start_time > GETDATE()",
                "@id", UserId, "@session", QueryId("session"));
            if (session == null) FailAndGo("This session can no longer be changed: it has started, it is completed or cancelled, or you do not deliver it.", "MySchedule.aspx");
            if (IsPostBack) return;

            litCourse.Text = (string)session["course_name"];
            litWhen.Text = Fmt.When(session["scheduled_start_time"]) + ", " + session["duration"] + " minutes, " + Fmt.Count((int)session["booked_count"], "student", "students") + " booked";
            litCancel.Text = RefundText(false);

            FillPicker(ddlSubstitute, Db.Query("SELECT * FROM dbo.h_EligibleSubstitutes(@id, @session) ORDER BY upcoming_sessions, tutor_name", "@id", UserId, "@session", SessionId), "tutor_id",
                r => r["tutor_name"] + ", " + (r["avg_rating"] == DBNull.Value ? "no reviews yet" : "rated " + Fmt.Money(r["avg_rating"])) + ", " + Fmt.Count((int)r["upcoming_sessions"], "upcoming session", "upcoming sessions"),
                "Choose a tutor");
            pnlSubstitute.Visible = ddlSubstitute.Items.Count > 1;
            pNobody.Visible = !pnlSubstitute.Visible;
        }

        private string RefundText(bool done)
        {
            decimal[] refunds = Db.Query("SELECT outstanding FROM dbo.h_SessionBookings(@id, @session) WHERE outstanding > 0", "@id", UserId, "@session", SessionId)
                .Rows.Cast<DataRow>().Select(r => (decimal)r[0]).ToArray();
            if (refunds.Length == 0) return done ? "Nobody had paid for it, so there was nothing to refund." : "Nobody has paid for this session, so there is nothing to refund.";
            string total = Fmt.Money(refunds.Sum()) + " in total.";
            return done ? Fmt.Count(refunds.Length, "student was", "students were") + " refunded, " + total
                        : Fmt.Count(refunds.Length, "student is", "students are") + " refunded, " + total;
        }

        protected void btnHandOver_Click(object sender, EventArgs e)
        {
            if (Picked(ddlSubstitute) == 0) { Fail("Choose the tutor who covers the session."); return; }
            string tutor = ddlSubstitute.SelectedItem.Text;
            ucConfirm.Ask("Hand this session over?", "Hand over", ddlSubstitute.SelectedValue,
                tutor.Substring(0, tutor.IndexOf(',')) + " delivers the " + Name + " and receives its payments.",
                "It leaves your schedule. The students keep their seats and no money is refunded.");
            pnlOptions.Visible = false;
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            ucConfirm.Ask("Cancel this session?", "Cancel session", "0", RefundText(false), "The " + Name + " is cancelled for everyone. This cannot be undone.");
            pnlOptions.Visible = false;
        }

        protected void ucConfirm_Cancelled(object sender, EventArgs e) { pnlOptions.Visible = true; }

        protected void ucConfirm_Confirmed(object sender, EventArgs e)
        {
            pnlOptions.Visible = true;
            int substitute = int.Parse(ucConfirm.Argument);
            string refunds = RefundText(true);
            DbResult result = Db.ExecProc("Cancel_Session", "@session_id", SessionId, "@tutor_id", UserId, "@substitute_tutor_id", substitute == 0 ? null : (object)substitute);
            if (!result.Ok) { Fail(result); return; }

            if (substitute == 0)
                Success("The " + Name + " is cancelled. " + refunds, "MySchedule.aspx");
            string tutor = (string)Db.QueryValue("SELECT tutor_name FROM TutorProfiles WHERE tutor_id = @id", "@id", substitute);
            Success(tutor + " now delivers the " + Name + ".", "MySchedule.aspx");
        }
    }
}
