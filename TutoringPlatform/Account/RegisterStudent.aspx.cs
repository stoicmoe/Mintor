using System;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Mintor.Account
{
    public partial class RegisterStudent : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (CurrentUser.IsSignedIn)
                Response.Redirect("~/" + CurrentUser.Type + "/Home.aspx");
        }

        protected void cvDob_ServerValidate(object source, ServerValidateEventArgs args)
        {
            args.IsValid = TryDob(args.Value, out DateTime dob) && dob < DateTime.Today;
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            TryDob(txtDob.Text, out DateTime dobValue);
            object dob = txtDob.Text.Trim() == "" ? null : (object)dobValue;

            DbResult r = Db.Exec("Student_Register",
                Db.P("@first_name", txtFirst.Text.Trim()),
                Db.P("@last_name", txtLast.Text.Trim()),
                Db.P("@username", txtUsername.Text.Trim()),
                Db.P("@password", txtPassword.Text),
                Db.P("@email", txtEmail.Text.Trim()),
                Db.P("@phone", Blank(txtPhone.Text)),
                Db.P("@address", Blank(txtAddress.Text)),
                Db.P("@date_of_birth", dob),
                Db.P("@preferred_language", Blank(ddlLanguage.SelectedValue)),
                Db.P("@grade_level", Blank(txtGrade.Text)),
                Db.P("@academic_interest", Blank(txtInterest.Text)));

            if (!r.Success) { Master.ShowResult(r, null); return; }
            Response.Redirect("~/Account/Login.aspx?registered=1");
        }

        static bool TryDob(string s, out DateTime dob)
        {
            dob = default(DateTime);
            if (string.IsNullOrWhiteSpace(s)) return true;
            return DateTime.TryParseExact(s.Trim(), "yyyy-MM-dd", CultureInfo.InvariantCulture,
                                          DateTimeStyles.None, out dob);
        }

        static object Blank(string s) => string.IsNullOrWhiteSpace(s) ? null : s.Trim();
    }
}
