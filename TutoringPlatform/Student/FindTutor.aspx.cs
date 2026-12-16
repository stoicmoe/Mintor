using System;
using System.Data;
using Mintor.Shared;

namespace Mintor.Student
{
    public partial class FindTutor : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Student();
            if (IsPostBack) return;

            DataTable courses = Db.Query("SELECT * FROM dbo.My_Learning_Summary(@id) WHERE enrollment_status = 'Active' ORDER BY course_name", "@id", UserId);
            pnlNoCourse.Visible = courses.Rows.Count == 0;
            pnlSearch.Visible = courses.Rows.Count > 0;
            if (courses.Rows.Count == 0) return;
            FillPicker(ddlCourse, courses, "course_id", r => (string)r["course_name"], null);
            Search(null);
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            decimal max = 0;
            bool limited = txtMaxRate.Text.Trim().Length > 0;
            if (limited && (!TryMoney(txtMaxRate, out max) || max <= 0)) { Fail("Enter the highest rate as a number above 0, or leave it empty."); return; }
            Search(limited ? (object)max : null);
        }

        private void Search(object maxRate)
        {
            Bind(rptTutors, Db.Query("SELECT * FROM dbo.Search_Tutors(@id, @course, @max) ORDER BY CASE WHEN avg_rating IS NULL THEN 1 ELSE 0 END, avg_rating DESC, reviews_count DESC, hourly_rate, tutor_id",
                "@id", UserId, "@course", Picked(ddlCourse), "@max", maxRate), pEmpty);
        }
    }
}
