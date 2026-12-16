using System;
using System.Data;

namespace Mintor.Shared
{
    public partial class RaiseDispute : AppPage
    {
        private bool IsStudent { get { return UserType == "Student"; } }

        private DataTable Sessions()
        {
            return IsStudent
                ? Db.Query("SELECT session_id, course_name, tutor_name, scheduled_start_time FROM dbo.h_MyPastSessions(@id) ORDER BY scheduled_start_time DESC", "@id", UserId)
                : Db.Query("SELECT session_id, course_name, NULL AS tutor_name, scheduled_start_time FROM dbo.My_Schedule(@id, '2000-01-01', @today) WHERE scheduled_start_time <= GETDATE() ORDER BY scheduled_start_time DESC",
                    "@id", UserId, "@today", DateTime.Today);
        }

        private DataTable Payments()
        {
            return IsStudent
                ? Db.Query("SELECT *, tutor_name AS other_name FROM dbo.h_MyPayments(@id) ORDER BY transaction_id DESC", "@id", UserId)
                : Db.Query("SELECT *, student_name AS other_name FROM dbo.h_MyDeliveredPayments(@id) ORDER BY transaction_id DESC", "@id", UserId);
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.StudentOrTutor();
            if (IsPostBack) return;

            FillPicker(ddlSession, Sessions(), "session_id",
                r => r["course_name"] + ", " + Fmt.When(r["scheduled_start_time"]) + (r["tutor_name"] == DBNull.Value ? "" : ", with " + r["tutor_name"]),
                "No session");
            FillPicker(ddlPayment, Payments(), "transaction_id",
                r => Fmt.Money(r["amount"]) + (IsStudent ? " to " : " from ") + r["other_name"] + " for " + r["course_name"] + " on " + Fmt.When(r["scheduled_start_time"]),
                "No payment");

            pnlForm.Visible = ddlSession.Items.Count > 1 || ddlPayment.Items.Count > 1;
            pnlNothing.Visible = !pnlForm.Visible;
        }

        protected void btnRaise_Click(object sender, EventArgs e)
        {
            int session = Picked(ddlSession), payment = Picked(ddlPayment);
            string description = txtDescription.Text.Trim();

            if (ddlCategory.SelectedValue == "") { Fail("Choose what the dispute is about."); return; }
            if (ddlCategory.SelectedValue == "Payment" && payment == 0) { Fail("A payment dispute needs a payment. Pick the payment from the list."); return; }
            if (session == 0 && payment == 0) { Fail("Choose the session or the payment that the dispute is about."); return; }
            if (description.Length == 0) { Fail("Describe what happened so that staff can look into it."); return; }
            if (description.Length > 500) { Fail("The description has " + description.Length + " characters. Shorten it to 500."); return; }
            if (ucUpload.HasFile)
            {
                string problem = ucUpload.Check();
                if (problem != null) { Fail(problem); return; }
            }

            if (payment > 0)
            {
                DataRow[] chosen = Payments().Select("transaction_id = " + payment);
                int paidSession = chosen.Length == 0 ? 0 : (int)chosen[0]["session_id"];
                if (session == 0) session = paidSession;
                else if (paidSession != 0 && paidSession != session)
                {
                    Fail("This payment belongs to a different session. Choose the matching session or leave the session empty.");
                    return;
                }
            }

            DbResult result = Db.ExecProc("Raise_Dispute",
                "@user_id", UserId, "@category", ddlCategory.SelectedValue, "@description", description,
                "@session_id", session == 0 ? null : (object)session,
                "@transaction_id", payment == 0 ? null : (object)payment);
            if (!result.Ok) { Fail(result); return; }

            DataRow dispute = Db.QueryRow("SELECT TOP 1 * FROM dbo.h_MyDisputes(@id) ORDER BY dispute_id DESC", "@id", UserId);
            string text = "Your dispute was sent to " + dispute["handler_name"] + ". Follow its status here.";
            if (ucUpload.HasFile)
            {
                DbResult upload = ucUpload.Save(UserId, "Dispute Evidence", (int)dispute["dispute_id"]);
                if (!upload.Ok)
                    FailAndGo(text + " The evidence could not be saved: " + Messages.For(upload) + " Add it again below.", "MyDisputes.aspx");
                text += " Your evidence is attached.";
            }
            Success(text, "MyDisputes.aspx");
        }
    }
}
