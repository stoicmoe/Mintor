using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI.WebControls;
using Mintor.Shared;

namespace Mintor.Student
{
    public partial class UpcomingSessions : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Student();
            if (!IsPostBack)
                Bind(rptSessions, Db.Query("SELECT * FROM dbo.h_MyUpcomingBookings(@id) ORDER BY scheduled_start_time", "@id", UserId), pEmpty);
        }

        private DataRow Booking(string session)
        {
            DataRow booking = Db.QueryRow("SELECT * FROM dbo.h_MyUpcomingBookings(@id) WHERE session_id = @session", "@id", UserId, "@session", int.Parse(session));
            if (booking == null) FailAndGo("This booking is no longer in your upcoming sessions. The list below is up to date.", "UpcomingSessions.aspx");
            return booking;
        }

        protected void rptSessions_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            DataRow b = Booking((string)e.CommandArgument);
            ucConfirm.Ask("Cancel this booking?", "Cancel booking", (string)e.CommandArgument,
                "You lose your seat in " + b["course_name"] + " with " + b["tutor_name"] + " on " + Fmt.When(b["scheduled_start_time"]) + ".",
                Fmt.Money(b["refund_amount"]) + " goes back to your wallet.");
            pnlSessions.Visible = false;
        }

        protected void ucConfirm_Cancelled(object sender, EventArgs e) { pnlSessions.Visible = true; }

        protected void ucConfirm_Confirmed(object sender, EventArgs e)
        {
            pnlSessions.Visible = true;
            DataRow b = Booking(ucConfirm.Argument);
            DbResult result = Db.ExecProc("Cancel_Booking", "@student_id", UserId, "@session_id", b["session_id"]);
            if (result.Ok) Success("Your " + b["course_name"] + " booking on " + Fmt.When(b["scheduled_start_time"]) + " is cancelled. " + Fmt.Money(b["refund_amount"]) + " is back in your wallet.", "UpcomingSessions.aspx");
            Fail(result, new Dictionary<int, string>
            {
                { ReturnCode.LimitExceeded, "Bookings can be cancelled up to 24 hours before the session starts. This session starts in " + Fmt.Span((int)b["minutes_left"]) + "." }
            });
        }
    }
}
