using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using Mintor.Shared;

namespace Mintor.Staff
{
    public partial class DisputeDetails : AppPage
    {
        private DataRow dispute;

        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Staff();
            dispute = Db.QueryRow("SELECT * FROM dbo.h_DisputeDetails(@id) WHERE dispute_id = @dispute", "@id", UserId, "@dispute", QueryId("dispute"));
            if (dispute == null) FailAndGo("This dispute is not assigned to you. Choose one from your list.", "MyDisputes.aspx");
            if (!IsPostBack) ShowDispute();
        }

        private decimal MaxRefund { get { return (decimal)dispute["max_refund"]; } }

        private void ShowDispute()
        {
            string status = (string)dispute["status"];
            litTitle.Text = dispute["category"] + " dispute from " + dispute["raised_by"];
            litDescription.Text = (string)dispute["description"];
            lblStatus.Text = status;
            lblStatus.CssClass = Fmt.Badge(status);

            var facts = new List<KeyValuePair<string, string>>();
            Action<string, string> add = (name, value) => facts.Add(new KeyValuePair<string, string>(name, value));
            add("Raised on", Fmt.Day(dispute["submission_date"]) + (status == "Resolved" ? "" : " (" + Fmt.Count((int)dispute["days_open"], "day", "days") + " ago)"));
            add("Contact", (string)dispute["raised_by_email"]);
            if (dispute["session_id"] == DBNull.Value) add("Session", "None linked");
            else
            {
                add("Session", dispute["course_name"] + ", " + Fmt.When(dispute["scheduled_start_time"]) + ", " + dispute["duration"] + " minutes");
                add("Tutor", (string)dispute["tutor_name"]);
                add("Session status", (string)dispute["session_status"]);
                if (dispute["attendance_status"] != DBNull.Value) add("Attendance of " + dispute["raised_by"], (string)dispute["attendance_status"]);
            }
            if (dispute["transaction_id"] == DBNull.Value) add("Payment", "None linked");
            else
            {
                add(dispute["transaction_type"].ToString(), Fmt.Money(dispute["payment_amount"]) + " by " + dispute["paid_by"] + " on " + Fmt.When(dispute["transaction_date"]));
                add("Payment status", "Pending".Equals(dispute["payment_status"]) ? "Held until the session is completed" : "Completed");
                add("Already refunded", Fmt.Money(dispute["already_refunded"]));
            }
            rptFacts.DataSource = facts;
            rptFacts.DataBind();

            Bind(rptEvidence, Db.Query("SELECT * FROM dbo.h_DisputeEvidence(@id, @dispute) ORDER BY document_id",
                "@id", UserId, "@dispute", dispute["dispute_id"]), pNoEvidence);

            pnlDecide.Visible = status != "Resolved";
            pnlRefund.Visible = MaxRefund > 0;
            btnEscalate.Visible = !IsTeamLead && status == "Open";
            if (MaxRefund > 0)
                litMaxRefund.Text = "The largest refund you can give is " + Fmt.Money(MaxRefund) + "." +
                    (!IsTeamLead && MaxRefund == 200m ? " Support Agents can refund at most 200.00. Escalate the dispute if more is due." : "");
            else if (!"Session Payment".Equals(dispute["transaction_type"]))
                litMaxRefund.Text = "No session payment is linked to this dispute, so it is resolved without a refund.";
            else
                litMaxRefund.Text = "The payment is already fully refunded, so the dispute is resolved without another refund.";
        }

        protected void btnResolve_Click(object sender, EventArgs e)
        {
            decimal refund = 0;
            if (pnlRefund.Visible && txtRefund.Text.Trim().Length > 0)
            {
                if (!TryMoney(txtRefund, out refund) || refund < 0) { Fail("Enter the refund as a number, for example 20 or 12.50, or leave it empty."); return; }
                if (refund > MaxRefund) { Fail("The largest refund you can give is " + Fmt.Money(MaxRefund) + ". Enter that amount or less."); return; }
            }
            ucConfirm.Ask("Resolve this dispute?", refund > 0 ? "Resolve and refund " + Fmt.Money(refund) : "Resolve without a refund",
                refund.ToString(CultureInfo.InvariantCulture),
                refund > 0 ? Fmt.Money(refund) + " goes back to the wallet of " + dispute["paid_by"] + "." : "No money is refunded.",
                "The dispute is closed as Resolved. This cannot be undone.");
            pnlDecide.Visible = false;
        }

        protected void btnEscalate_Click(object sender, EventArgs e)
        {
            ucConfirm.Ask("Escalate this dispute?", "Escalate", "escalate",
                "It goes to the Team Lead with the fewest escalated disputes.",
                "It leaves your list and you cannot resolve it any more.");
            pnlDecide.Visible = false;
        }

        protected void ucConfirm_Cancelled(object sender, EventArgs e) { pnlDecide.Visible = true; }

        protected void ucConfirm_Confirmed(object sender, EventArgs e)
        {
            pnlDecide.Visible = true;
            DbResult result;
            if (ucConfirm.Argument == "escalate")
            {
                result = Db.ExecProc("Escalate_Dispute", "@dispute_id", dispute["dispute_id"], "@support_agent_id", UserId);
                if (result.Ok) Success("The dispute from " + dispute["raised_by"] + " was escalated to a Team Lead.", "MyDisputes.aspx");
            }
            else
            {
                decimal refund = decimal.Parse(ucConfirm.Argument, CultureInfo.InvariantCulture);
                result = Db.ExecProc("Resolve_Dispute", "@dispute_id", dispute["dispute_id"], "@staff_id", UserId,
                    "@refund_amount", refund > 0 ? (object)refund : null);
                if (result.Ok) Success("The dispute from " + dispute["raised_by"] + " is resolved. " +
                    (refund > 0 ? Fmt.Money(refund) + " was refunded to " + dispute["paid_by"] + "." : "No money was refunded."), "MyDisputes.aspx");
            }
            Fail(result);
        }
    }
}
