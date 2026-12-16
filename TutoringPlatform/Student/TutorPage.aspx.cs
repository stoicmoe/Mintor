using System;
using System.Data;
using System.Linq;
using Mintor.Shared;

namespace Mintor.Student
{
    public partial class TutorPage : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Student();
            DataRow tutor = Db.QueryRow("SELECT * FROM TutorProfiles WHERE tutor_id = @tutor", "@tutor", QueryId("tutor"));
            if (tutor == null) FailAndGo("This tutor does not exist. Choose one from the search.", "FindTutor.aspx");

            litName.Text = (string)tutor["tutor_name"];
            lblStatus.Text = (string)tutor["verification_status"];
            lblStatus.CssClass = Fmt.Badge(tutor["verification_status"]);
            litProfile.Text = Fmt.Count((int)tutor["years_of_experience"], "year", "years") + " of experience, approved for " + Fmt.Count((int)tutor["approved_courses"], "course", "courses")
                + ", usual rate " + Fmt.Money(tutor["hourly_rate"]) + " per hour";

            DataRow rating = Db.QueryRow("SELECT * FROM dbo.My_Rating_Summary(@tutor)", "@tutor", QueryId("tutor"));
            int reviews = (int)rating["reviews_count"];
            litRating.Text = reviews == 0 ? "No reviews yet" : "Rated " + Fmt.Money(rating["avg_rating"]) + " of 5 from " + Fmt.Count(reviews, "review", "reviews");
            rptStars.DataSource = new[] { "five", "four", "three", "two", "one" }.Select((name, i) => new
            {
                Stars = Fmt.Count(5 - i, "star", "stars"),
                Reviews = (int)rating[name + "_star"],
                Percent = reviews == 0 ? 0 : 100 * (int)rating[name + "_star"] / reviews
            });
            rptStars.DataBind();

            Bind(rptSessions, Db.Query("SELECT * FROM dbo.h_BookableSessions(@id) WHERE tutor_id = @tutor ORDER BY scheduled_start_time", "@id", UserId, "@tutor", QueryId("tutor")), pEmpty);
        }

        protected string WhyNot(DataRowView session)
        {
            if ((int)session["tutor_id"] == UserId) return "You teach this session";
            if ((bool)session["already_booked"]) return "Already booked";
            if (!(bool)session["is_enrolled"]) return "Enroll in this course first";
            if ((int)session["seats_left"] <= 0) return "Full";
            return "";
        }
    }
}
