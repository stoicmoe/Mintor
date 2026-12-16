using System;
using System.Text.RegularExpressions;

namespace Mintor.Staff
{
    public partial class CreateStaff : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.TeamLead();
            if (IsPostBack) return;
            FillPicker(ddlLead, Db.Query("SELECT * FROM dbo.h_TeamLeadList ORDER BY team_lead_name"), "team_lead_id",
                r => r["team_lead_name"] + " (" + r["username"] + ")", null);
            ddlLead.SelectedValue = UserId.ToString();
        }

        protected void ddlRole_Changed(object sender, EventArgs e) { lblLead.Visible = ddlRole.SelectedValue == "Support Agent"; }

        private static object Blank(string s) { return string.IsNullOrWhiteSpace(s) ? null : s.Trim(); }

        protected void btnCreate_Click(object sender, EventArgs e)
        {
            bool agent = ddlRole.SelectedValue == "Support Agent";
            DateTime dob = DateTime.MinValue;
            if (txtFirst.Text.Trim() == "" || txtLast.Text.Trim() == "" || txtUsername.Text.Trim() == "" || txtPassword.Text == "" || txtEmail.Text.Trim() == "")
            { Fail("Fill in the first name, last name, username, password and email."); return; }
            if (!Check.Email(txtEmail.Text)) { Fail("Enter an email like name@example.com."); return; }
            if (txtPhone.Text.Trim() != "" && !Regex.IsMatch(txtPhone.Text.Trim(), @"^\+?[0-9]{7,14}$")) { Fail("Use digits only for the phone, 7 to 14 of them, with an optional + at the start."); return; }
            if (txtDob.Text.Trim() != "" && (!TryDate(txtDob, out dob) || dob >= DateTime.Today)) { Fail("Enter a date of birth before today, or leave it empty."); return; }
            if (agent && Picked(ddlLead) == 0) { Fail("Choose the Team Lead of the new Support Agent."); return; }

            string username = txtUsername.Text.Trim();
            DbResult result = Db.ExecProc("Create_Staff",
                "@first_name", txtFirst.Text.Trim(), "@last_name", txtLast.Text.Trim(), "@username", username,
                "@password", txtPassword.Text, "@email", txtEmail.Text.Trim(), "@phone", Blank(txtPhone.Text),
                "@address", Blank(txtAddress.Text), "@date_of_birth", txtDob.Text.Trim() == "" ? null : (object)dob,
                "@preferred_language", Blank(ddlLanguage.SelectedValue), "@role", ddlRole.SelectedValue, "@team_lead_id", UserId);
            if (!result.Ok) { Fail(result); return; }

            string text = ddlRole.SelectedValue + " account " + username + " was created.";
            if (agent)
            {
                int newId = (int)Db.QueryValue("SELECT UserID FROM [User] WHERE Username = @u", "@u", username);
                DbResult link = Db.ExecProc("h_SetAgentTeamLead", "@agent_id", newId, "@team_lead_id", Picked(ddlLead));
                text += link.Ok ? " Their Team Lead is " + ddlLead.SelectedItem.Text + "." : " " + link.Message;
            }
            Success(text + " They can log in as Staff now.", "CreateStaff.aspx");
        }
    }
}
