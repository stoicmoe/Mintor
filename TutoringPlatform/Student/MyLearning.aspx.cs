using System;
using System.Data;
using Mintor.Shared;

namespace Mintor.Student
{
    public partial class MyLearning : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Student();
            Bind(rptCourses, Db.Query(
                "SELECT * FROM dbo.h_MyLearningDetails(@id) ORDER BY CASE enrollment_status WHEN 'Active' THEN 0 WHEN 'Completed' THEN 1 ELSE 2 END, course_name", "@id", UserId), pEmpty);
            pHow.Visible = rptCourses.Visible;
        }

        protected static string Finish(DataRowView course)
        {
            if ("Completed".Equals(course["enrollment_status"])) return "Already finished";
            if ("Withdrawn".Equals(course["enrollment_status"])) return "You withdrew from this course";
            if ((decimal)course["progress_percentage"] == 0) return "Shown after your first progress update";
            if (course["estimated_finish_date"] == DBNull.Value) return "More than 5 years away at your current pace";
            return "Around " + Fmt.Day(course["estimated_finish_date"]);
        }
    }
}
