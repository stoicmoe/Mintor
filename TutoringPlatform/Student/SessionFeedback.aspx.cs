using System;
using System.Data;
using Mintor.Shared;

namespace Mintor.Student
{
    public partial class SessionFeedback : AppPage
    {
        private DataRow session;
        private string Self { get { return "SessionFeedback.aspx?session=" + session["session_id"]; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Student();
            session = Db.QueryRow("SELECT * FROM dbo.h_MyPastSessions(@id) WHERE session_id = @session AND can_review = 1", "@id", UserId, "@session", QueryId("session"));
            if (session == null) FailAndGo("You can review only completed sessions you attended. Choose one from your list.", "PastSessions.aspx");

            litCourse.Text = session["course_name"] + " with " + session["tutor_name"];
            litWhen.Text = Fmt.When(session["scheduled_start_time"]) + ", " + session["duration"] + " minutes";
            pnlReview.Visible = (bool)session["waiting_for_review"];
            pnlReviewed.Visible = !pnlReview.Visible;
            if (pnlReviewed.Visible)
            {
                litStars.Text = "You gave " + Fmt.Count((int)session["rating"], "star", "stars");
                litComments.Text = Fmt.Text(session["review_comments"]);
            }
            if (!IsPostBack) txtFeedback.Text = session["feedback"] as string ?? "";
        }

        protected void btnReview_Click(object sender, EventArgs e)
        {
            string comments = txtComments.Text.Trim();
            if (rblRating.SelectedIndex < 0) { Fail("Choose a rating from 1 to 5 stars."); return; }
            if (comments.Length > 500) { Fail("The comments have " + comments.Length + " characters. Shorten them to 500."); return; }

            DbResult result = Db.ExecProc("Submit_Review", "@student_id", UserId, "@session_id", session["session_id"],
                "@rating", int.Parse(rblRating.SelectedValue), "@comments", comments.Length == 0 ? null : comments);
            if (result.Ok) Success("Thank you. Your review of " + session["tutor_name"] + " is published.", Self);
            Fail(result);
        }

        protected void btnFeedback_Click(object sender, EventArgs e)
        {
            string feedback = txtFeedback.Text.Trim();
            if (feedback.Length == 0) { Fail("Write your feedback first."); return; }
            if (feedback.Length > 500) { Fail("The feedback has " + feedback.Length + " characters. Shorten it to 500."); return; }

            DbResult result = Db.ExecProc("Submit_Session_Feedback", "@student_id", UserId, "@session_id", session["session_id"], "@feedback", feedback);
            if (result.Ok) Success("Your feedback is saved.", Self);
            Fail(result);
        }
    }
}
