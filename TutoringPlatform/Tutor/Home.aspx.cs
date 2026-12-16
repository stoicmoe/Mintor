using System;
using System.Data;
using System.Web;

namespace Mintor.Tutor
{
    public partial class Home : TutorPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            DataTable t = Db.Query("SELECT * FROM dbo.h_TutorProfile(@id)", Db.P("@id", CurrentUser.Id));
            if (t.Rows.Count == 0) { Master.ShowError("We couldn't load your profile. Log out and log in again."); return; }
            DataRow r = t.Rows[0];

            lblName.Text = HttpUtility.HtmlEncode(r["full_name"]);
            bool verified = (string)r["verification_status"] == "Verified";
            lblStatus.Text = verified ? "Verified" : "Unverified";
            lblStatus.CssClass = verified ? "badge good" : "badge wait";
            lblStatusHint.Text = verified ? "" : "Upload your certification under My documents so a Support Agent can verify you.";
            lblExperience.Text = r["years_of_experience"] + " years, " +
                                 Show.Money(Convert.ToDecimal(r["default_hourly_rate"])) + " per hour";

            gvCourses.DataSource = Db.Query("SELECT * FROM dbo.h_TutorApprovedCourses(@id) ORDER BY course_name",
                                            Db.P("@id", CurrentUser.Id));
            gvCourses.DataBind();
        }
    }
}
