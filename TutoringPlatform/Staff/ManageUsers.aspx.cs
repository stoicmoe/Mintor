using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI.WebControls;

namespace Mintor.Staff
{
    public partial class ManageUsers : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Admin();
            if (!IsPostBack) ShowUsers();
        }

        void ShowUsers()
        {
            Bind(rptUsers, Db.Query(
                "SELECT * FROM dbo.h_AdminUsers() WHERE @role = '' OR role = @role " +
                "ORDER BY CASE role WHEN 'Admin' THEN 0 ELSE 1 END, full_name",
                "@role", ddlFilter.SelectedValue), pEmpty);
        }

        protected void ddlFilter_Changed(object sender, EventArgs e) { ShowUsers(); }

        protected void ddlNewRole_Changed(object sender, EventArgs e)
        {
            pnlTutor.Visible = ddlNewRole.SelectedValue == "Tutor";
            ShowUsers();
        }

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            string role = ddlNewRole.SelectedValue;
            string first = txtFirst.Text.Trim(), last = txtLast.Text.Trim(), user = txtUsername.Text.Trim(), email = txtEmail.Text.Trim();
            if (first == "" || last == "" || user == "" || txtPassword.Text == "" || email == "")
            {
                Fail("Fill in the name, username, password and email.");
                ShowUsers();
                return;
            }

            DbResult r;
            if (role == "Student")
                r = Db.ExecProc("Student_Register", "@first_name", first, "@last_name", last, "@username", user,
                    "@password", txtPassword.Text, "@email", email, "@phone", null, "@address", null, "@date_of_birth", null,
                    "@preferred_language", null, "@grade_level", null, "@academic_interest", null);
            else if (role == "Tutor")
            {
                if (!int.TryParse(txtYears.Text.Trim(), out int years) || years < 0 || !TryMoney(txtRate, out decimal rate) || rate <= 0)
                {
                    Fail("For a tutor, enter years of experience (0 or more) and an hourly rate above 0, like 150.00.");
                    ShowUsers();
                    return;
                }
                r = Db.ExecProc("Tutor_Register", "@first_name", first, "@last_name", last, "@username", user,
                    "@password", txtPassword.Text, "@email", email, "@phone", null, "@address", null, "@date_of_birth", null,
                    "@preferred_language", null, "@years_of_experience", years, "@hourly_rate", rate);
            }
            else
            {
                r = Db.ExecProc("Create_Staff", "@first_name", first, "@last_name", last, "@username", user,
                    "@password", txtPassword.Text, "@email", email, "@phone", null, "@address", null, "@date_of_birth", null,
                    "@preferred_language", null, "@role", role, "@team_lead_id", UserId);
                if (r.Ok && role == "Support Agent")
                {
                    object id = Db.Scalar("SELECT UserID FROM [User] WHERE Username = @u", "@u", user);
                    Db.ExecProc("dbo.h_SetAgentTeamLead", "@agent_id", id, "@team_lead_id", UserId);
                }
            }

            if (r.Ok) Success(first + " " + last + " was added as " + (role == "Student" ? "a student" : role == "Tutor" ? "a tutor" : "a " + role) +
                ". They can log in as " + user + " now.", "ManageUsers.aspx");
            Fail(r);
            ShowUsers();
        }

        DataRow FindUser(string id)
        {
            DataRow u = Db.QueryRow("SELECT * FROM dbo.h_AdminUsers() WHERE user_id = @id", "@id", int.Parse(id));
            if (u == null) FailAndGo("This user no longer exists.", "ManageUsers.aspx");
            return u;
        }

        protected void rptUsers_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "Remove") return;
            DataRow u = FindUser((string)e.CommandArgument);
            var effects = new List<string> { u["full_name"] + " (" + u["role"] + ") is deleted and can't log in again." };
            if ((int)u["sessions_owned"] > 0)
                effects.Add(Fmt.Count((int)u["sessions_owned"], "session", "sessions") + " they teach are deleted, with every booking and payment in them. Those students get their money back.");
            if ((int)u["bookings"] > 0)
                effects.Add(Fmt.Count((int)u["bookings"], "booking", "bookings") + " and their reviews are deleted.");
            if ((int)u["wallet_transactions"] > 0)
                effects.Add("Their wallet and " + Fmt.Count((int)u["wallet_transactions"], "transaction", "transactions") + " are deleted.");
            if (u["role"].ToString() == "Support Agent" || u["role"].ToString() == "Team Lead")
                effects.Add("Disputes and requests assigned to them move to you.");
            effects.Add("This can't be undone.");

            ucConfirm.Ask("Remove " + u["full_name"] + "?", "Remove for good", u["user_id"].ToString(), effects.ToArray());
            pnlMain.Visible = false;
        }

        protected void ucConfirm_Cancelled(object sender, EventArgs e) { pnlMain.Visible = true; ShowUsers(); }

        protected void ucConfirm_Confirmed(object sender, EventArgs e)
        {
            pnlMain.Visible = true;
            DataRow u = FindUser(ucConfirm.Argument);
            string photo = ProfilePicture.FileOf(u["user_id"]);
            DbResult r = Db.ExecProc("dbo.h_Admin_DeleteUser", "@admin_id", UserId, "@user_id", u["user_id"]);
            if (r.Ok) ProfilePicture.TryDelete(photo);
            if (r.Ok) Success(u["full_name"] + " was removed.", "ManageUsers.aspx");
            Fail(r);
            ShowUsers();
        }
    }
}
