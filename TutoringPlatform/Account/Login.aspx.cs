using System;
using System.Data;
using System.Web.UI;

namespace Mintor.Account
{
    public partial class Login : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            if (CurrentUser.IsSignedIn)
                Response.Redirect("~/" + CurrentUser.Type + "/Home.aspx");
            if (Request.QueryString["registered"] == "1")
                Master.ShowResult(new DbResult { Success = true }, "Your account is ready. Log in to continue.");
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            string type = rblType.SelectedValue;
            // Picked from three fixed strings, never from user input, so this is safe.
            string fn = type == "Student" ? "StudentLoginValidation"
                      : type == "Tutor"   ? "TutorLoginValidation"
                      :                     "StaffLoginValidation";
            string user = txtUsername.Text.Trim();

            bool ok = Convert.ToBoolean(Db.Scalar("SELECT dbo." + fn + "(@u, @p)",
                          Db.P("@u", user), Db.P("@p", txtPassword.Text)));
            if (!ok)
            {
                Master.ShowError("Wrong username or password, or the account is not active.");
                return;
            }

            DataRow me = Db.Query("SELECT * FROM dbo.h_UserIdentity(@u)", Db.P("@u", user)).Rows[0];
            CurrentUser.SignIn((int)me["user_id"], type,
                type == "Staff" ? me["staff_role"] as string : null,
                (string)me["full_name"],
                (bool)me["is_student"] && (bool)me["is_tutor"]);
            Response.Redirect("~/" + type + "/Home.aspx");
        }
    }
}
