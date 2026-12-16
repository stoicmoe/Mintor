using System;

namespace Mintor.Staff
{
    public partial class CourseCatalog : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.TeamLead();
            if (IsPostBack) return;
            rptCourses.DataSource = Db.Query("SELECT * FROM CourseCatalog ORDER BY subject_category, course_name");
            rptCourses.DataBind();
        }

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            string name = txtName.Text.Trim(), subject = txtSubject.Text.Trim(), description = txtDescription.Text.Trim();
            if (name == "" || subject == "") { Fail("Fill in the course name and the subject."); return; }

            DbResult r = Db.ExecProc("Add_Course", "@course_name", name, "@subject_category", subject,
                "@description", description == "" ? null : description, "@language", ddlLanguage.SelectedValue, "@team_lead_id", UserId);
            if (r.Ok) Success(name + " (" + ddlLanguage.SelectedValue + ") was added to the catalog. Tutors can now ask to teach it.", "CourseCatalog.aspx");
            Fail(r);
        }
    }
}
