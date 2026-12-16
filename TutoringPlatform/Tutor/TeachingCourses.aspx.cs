using System;
using System.Data;
using System.Web.UI.WebControls;
using Mintor.Shared;

namespace Mintor.Tutor
{
    public partial class TeachingCourses : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Tutor();
            if (IsPostBack) return;

            pVerify.Visible = !"Verified".Equals(Db.QueryValue("SELECT verification_status FROM TutorProfiles WHERE tutor_id = @id", "@id", UserId));
            rptCourses.DataSource = Db.Query(
                "SELECT c.course_id, c.course_name, c.subject_category, c.[language], " +
                "m.assessment_score, m.assessment_result, m.approval_status, m.hourly_rate, m.can_be_approved " +
                "FROM CourseCatalog AS c LEFT JOIN dbo.h_MyTeachingCourses(@id) AS m ON m.course_id = c.course_id " +
                "ORDER BY CASE WHEN m.course_id IS NULL THEN 1 ELSE 0 END, c.course_name, c.[language]", "@id", UserId);
            rptCourses.DataBind();
        }

        protected static bool CanRequest(DataRowView course)
        {
            return "Pass".Equals(course["assessment_result"])
                && (course["approval_status"] == DBNull.Value || "Rejected".Equals(course["approval_status"]));
        }

        protected static string NextStep(DataRowView course)
        {
            string result = course["assessment_result"] as string, request = course["approval_status"] as string;
            if (request == "Approved") return "Nothing left to do, you can create sessions.";
            if (result == null)
                return request == "Pending"
                    ? "Record your assessment. Your request cannot be approved without it."
                    : "Take the assessment. You need 60 or more to pass.";
            if (result == "Fail") return "Take the assessment again. You need 60 or more to pass.";
            if (request == "Pending")
                return true.Equals(course["can_be_approved"])
                    ? "Wait for a Support Agent to review your request."
                    : "Upload your certification. Your request can be approved once you are verified.";
            if (request == "Rejected") return "Your request was rejected. Ask again with an hourly rate.";
            return "Ask to teach this course with an hourly rate.";
        }

        protected void rptCourses_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int course = int.Parse((string)e.CommandArgument);
            string name = (string)Db.QueryValue("SELECT course_name FROM CourseCatalog WHERE course_id = @id", "@id", course);

            if (e.CommandName == "Assess")
            {
                int score;
                if (!int.TryParse(((TextBox)e.Item.FindControl("txtScore")).Text, out score) || score < 0 || score > 100)
                {
                    Fail("Enter your " + name + " score as a whole number from 0 to 100.");
                    return;
                }
                DbResult assessed = Db.ExecProc("Submit_Assessment", "@tutor_id", UserId, "@course_id", course, "@score", score);
                if (assessed.Ok)
                    Success(score >= 60 ? "You passed the " + name + " assessment with " + score + "."
                                        : "You scored " + score + " in " + name + ". You need 60 to pass and can try again.", "TeachingCourses.aspx");
                Fail(assessed);
                return;
            }

            decimal rate;
            if (!TryMoney((TextBox)e.Item.FindControl("txtRate"), out rate) || rate <= 0 || rate > 500)
            {
                Fail("Enter an hourly rate for " + name + " above 0 and up to 500.00.");
                return;
            }
            DbResult result = e.CommandName == "Rate"
                ? Db.ExecProc("Update_Course_Rate", "@tutor_id", UserId, "@course_id", course, "@new_rate", rate)
                : Db.ExecProc("Request_To_Teach", "@tutor_id", UserId, "@course_id", course, "@hourly_rate", rate);
            if (result.Ok)
                Success(e.CommandName == "Rate"
                    ? "Your rate for " + name + " is now " + Fmt.Money(rate) + " per hour. Seats that are already booked keep their old price."
                    : "Your request to teach " + name + " for " + Fmt.Money(rate) + " per hour was sent.", "TeachingCourses.aspx");
            Fail(result);
        }
    }
}
