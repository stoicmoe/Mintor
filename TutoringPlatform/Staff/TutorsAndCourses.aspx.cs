using System;
using System.Data;
using System.Linq;
using Mintor.Shared;

namespace Mintor.Staff
{
    public partial class TutorsAndCourses : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Staff();
            Bind(rptTutors, Db.Query(
                "SELECT t.*, p.years_of_experience, p.verification_status, p.approved_courses FROM TopRatedTutors AS t " +
                "JOIN TutorProfiles AS p ON p.tutor_id = t.tutor_id ORDER BY t.avg_rating DESC, t.reviews_count DESC, t.tutor_id"), pNoTutors);

            DataTable courses = Db.Query(
                "SELECT *, CAST(1.0 * active_enrollments / NULLIF(approved_tutors, 0) AS DECIMAL(10,2)) AS students_per_tutor, " +
                "CASE WHEN active_enrollments > 0 AND (approved_tutors = 0 OR 1.0 * active_enrollments / approved_tutors > " +
                "(SELECT 1.0 * SUM(active_enrollments) / NULLIF(SUM(approved_tutors), 0) FROM CourseCatalog)) THEN 1 ELSE 0 END AS needs_tutors " +
                "FROM CourseCatalog ORDER BY needs_tutors DESC, CASE WHEN approved_tutors = 0 THEN 0 ELSE 1 END, students_per_tutor DESC, active_enrollments DESC, course_name");
            rptCourses.DataSource = courses;
            rptCourses.DataBind();

            string[] names = courses.Rows.Cast<DataRow>().Where(r => (int)r["needs_tutors"] == 1).Select(r => (string)r["course_name"]).ToArray();
            litCourses.Text = names.Length == 0
                ? "No course has more students per tutor than the platform average."
                : string.Join(", ", names) + (names.Length == 1 ? " has" : " have") + " more students per tutor than the platform average, or no tutor at all.";
        }
    }
}
