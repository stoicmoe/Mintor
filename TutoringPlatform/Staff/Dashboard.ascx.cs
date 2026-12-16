using System;
using System.Collections.Generic;
using System.Data;
using Mintor.Shared;

namespace Mintor.Staff
{
    public partial class Dashboard : System.Web.UI.UserControl
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            DataTable warnings = Db.Query("SELECT * FROM dbo.h_PaymentWarnings() ORDER BY scheduled_start_time, student_name");
            pnlWarnings.Visible = warnings.Rows.Count > 0;
            pnlHealthy.Visible = warnings.Rows.Count == 0;
            litWarnings.Text = Fmt.Count(warnings.Rows.Count, "booking has", "bookings have") + " inconsistent payments";
            rptWarnings.DataSource = warnings;
            rptWarnings.DataBind();

            DataRow today = Db.QueryRow("SELECT * FROM dbo.Platform_Health_Snapshot()");
            rptFigures.DataSource = new Dictionary<string, object>
            {
                { "sessions today", today["sessions_today"] },
                { "bookings today", today["bookings_today"] },
                { "unresolved disputes", today["open_disputes"] },
                { "time-off requests waiting", today["pending_time_off_requests"] },
                { "active tutors", today["active_tutors"] },
                { "active students", today["active_students"] }
            };
            rptFigures.DataBind();
        }

        protected static string Explain(object issue)
        {
            switch ((string)issue)
            {
                case "Missing Payment": return "The seat was booked without a payment.";
                case "Missing Refund": return "The session was cancelled but the student was not fully refunded.";
                default: return "The session is completed but the payment is still held.";
            }
        }
    }
}
