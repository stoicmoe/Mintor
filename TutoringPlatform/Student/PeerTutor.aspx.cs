using System;
using System.Data;

namespace Mintor.Student
{
    public partial class PeerTutor : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Student();
            if (IsPostBack) return;
            DataTable done = Db.Query("SELECT * FROM dbo.My_Learning_Summary(@id) WHERE enrollment_status = 'Completed' ORDER BY course_name", "@id", UserId);
            pnlNone.Visible = done.Rows.Count == 0;
            pnlForm.Visible = done.Rows.Count > 0;
            FillPicker(ddlCourse, done, "course_id", r => (string)r["course_name"], "Choose a course");
            Bind(rptRequests, Db.Query("SELECT * FROM dbo.h_MyTeachingCourses(@id) WHERE approval_status IS NOT NULL ORDER BY course_name", "@id", UserId), pEmpty);
        }

        protected void btnApply_Click(object sender, EventArgs e)
        {
            decimal rate;
            if (Picked(ddlCourse) == 0) { Fail("Choose the course you want to teach."); return; }
            if (!TryMoney(txtRate, out rate) || rate <= 0 || rate > 500) { Fail("Enter an hourly rate above 0 and at most 500.00, like 100.00."); return; }

            DbResult r = Db.ExecProc("Apply_As_Peer_Tutor", "@student_id", UserId, "@course_id", Picked(ddlCourse), "@hourly_rate", rate);
            if (!r.Ok) { Fail(r); return; }

            Session["IsPeerTutor"] = true;
            Success("You applied to teach " + ddlCourse.SelectedItem.Text + " for " + Fmt.Money(rate) + " per hour. Next: press Switch to tutor view, open Teaching courses and record your assessment score.", "PeerTutor.aspx");
        }
    }
}
