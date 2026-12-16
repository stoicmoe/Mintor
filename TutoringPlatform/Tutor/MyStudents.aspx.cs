using System;
using System.Data;
using System.Globalization;
using System.Web.UI.WebControls;
using Mintor.Shared;

namespace Mintor.Tutor
{
    public partial class MyStudents : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Tutor();
            if (IsPostBack) return;
            FillPicker(ddlCourse, Db.Query("SELECT DISTINCT course_id, course_name FROM dbo.h_MyStudents(@id) ORDER BY course_name", "@id", UserId), "course_id", r => (string)r["course_name"], "All courses");
            ShowStudents();
        }

        private void ShowStudents()
        {
            Bind(rptStudents, Db.Query("SELECT * FROM dbo.h_MyStudents(@id) WHERE @course = 0 OR course_id = @course ORDER BY course_name, student_name",
                "@id", UserId, "@course", Picked(ddlCourse)), pEmpty);
            pnlFilter.Visible = ddlCourse.Items.Count > 1;
        }

        protected void ddlCourse_Changed(object sender, EventArgs e) { ShowStudents(); }

        protected void rptStudents_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            string[] ids = ((string)e.CommandArgument).Split('|');
            DataRow student = Student(ids);
            decimal progress, current = (decimal)student["progress_percentage"];
            if (!TryMoney((TextBox)e.Item.FindControl("txtProgress"), out progress) || progress < 0 || progress > 100)
            {
                Fail("Enter the progress of " + student["student_name"] + " as a number from 0 to 100.");
                return;
            }
            if (progress <= current)
            {
                Fail(student["student_name"] + " is already at " + Fmt.Number(current) + "%. Progress can only go up, so enter a higher number.");
                return;
            }
            if (progress < 100) { Update(ids, progress); return; }

            ucConfirm.Ask("Complete the course for " + student["student_name"] + "?", "Set to 100%", e.CommandArgument + "|100",
                "The enrollment in " + student["course_name"] + " becomes Completed. This cannot be undone.",
                student["student_name"] + " cannot book more sessions of this course, and may apply to teach it.");
            pnlStudents.Visible = false;
        }

        protected void ucConfirm_Cancelled(object sender, EventArgs e) { pnlStudents.Visible = true; }

        protected void ucConfirm_Confirmed(object sender, EventArgs e)
        {
            pnlStudents.Visible = true;
            string[] parts = ucConfirm.Argument.Split('|');
            Update(parts, decimal.Parse(parts[2], CultureInfo.InvariantCulture));
        }

        private DataRow Student(string[] ids)
        {
            DataRow student = Db.QueryRow("SELECT * FROM dbo.h_MyStudents(@id) WHERE student_id = @student AND course_id = @course",
                "@id", UserId, "@student", int.Parse(ids[0]), "@course", int.Parse(ids[1]));
            if (student == null) FailAndGo("This student is not in your list any more.", "MyStudents.aspx");
            return student;
        }

        private void Update(string[] ids, decimal progress)
        {
            DataRow student = Student(ids);
            DbResult result = Db.ExecProc("Update_Enrollment_Progress", "@tutor_id", UserId, "@student_id", student["student_id"], "@course_id", student["course_id"], "@progress_percentage", progress);
            if (result.Ok)
                Success(student["student_name"] + (progress == 100 ? " has completed " + student["course_name"] + "." : " is now at " + Fmt.Number(progress) + "% in " + student["course_name"] + "."), "MyStudents.aspx");
            Fail(result);
        }
    }
}
