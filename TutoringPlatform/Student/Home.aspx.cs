using System;
using System.Data;
using System.Web;

namespace Mintor.Student
{
    public partial class Home : StudentPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            DataTable t = Db.Query("SELECT * FROM dbo.h_StudentProfile(@id)", Db.P("@id", CurrentUser.Id));
            if (t.Rows.Count == 0) { Master.ShowError("We couldn't load your profile. Log out and log in again."); return; }
            DataRow r = t.Rows[0];

            lblName.Text = HttpUtility.HtmlEncode(r["full_name"]);
            lblBalance.Text = Show.Money(Convert.ToDecimal(r["available_balance"]));

            if (r["next_session_id"] == DBNull.Value)
                lblNext.Text = "No upcoming sessions.";
            else
                lblNext.Text = HttpUtility.HtmlEncode(r["next_course_name"]) + " with " +
                               HttpUtility.HtmlEncode(r["next_tutor_name"]) + " · " +
                               Show.Date((DateTime)r["next_start_time"]) +
                               " (" + r["next_duration"] + " min)";
        }
    }
}
