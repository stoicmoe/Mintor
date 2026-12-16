using System;
using System.Data;
using System.Web.UI.WebControls;

namespace Mintor.Staff
{
    public partial class PendingDocuments : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.SupportAgent();
            if (!IsPostBack) Show();
        }

        private void Show()
        {
            Bind(rptDocuments, Db.Query("SELECT * FROM dbo.h_PendingDocuments ORDER BY upload_date, document_id"), pEmpty);
        }

        private DataRow Document(string id)
        {
            DataRow d = Db.QueryRow("SELECT * FROM dbo.h_PendingDocuments WHERE document_id = @id", "@id", int.Parse(id));
            if (d == null) FailAndGo("This document was already checked. The list below is up to date.", "PendingDocuments.aspx");
            return d;
        }

        protected void rptDocuments_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            DataRow d = Document((string)e.CommandArgument);
            bool verify = e.CommandName == "Verified";
            bool makesVerified = verify && "Tutor Certification".Equals(d["document_type"]) && "Unverified".Equals(d["tutor_verification_status"]);
            ucConfirm.Ask((verify ? "Verify " : "Reject ") + "the " + d["document_type"] + " of " + d["uploader_name"] + "?",
                verify ? "Verify document" : "Reject document", e.CommandName + "|" + d["document_id"],
                "File: " + d["file_name"] + ", uploaded on " + Fmt.Day(d["upload_date"]) + ".",
                makesVerified ? d["uploader_name"] + " becomes a Verified tutor." : "The document is marked " + e.CommandName + ".",
                "This decision cannot be changed later.");
            pnlList.Visible = false;
        }

        protected void ucConfirm_Cancelled(object sender, EventArgs e) { pnlList.Visible = true; }

        protected void ucConfirm_Confirmed(object sender, EventArgs e)
        {
            pnlList.Visible = true;
            string[] parts = ucConfirm.Argument.Split('|');
            DataRow d = Document(parts[1]);
            DbResult result = Db.ExecProc("Verify_Document", "@document_id", d["document_id"], "@support_agent_id", UserId, "@decision", parts[0]);
            if (!result.Ok) { Fail(result); return; }

            string text = "The " + d["document_type"] + " of " + d["uploader_name"] + " is " + parts[0].ToLowerInvariant() + ".";
            object now = Db.QueryValue("SELECT verification_status FROM TutorProfiles WHERE tutor_id = @id", "@id", d["uploader_id"]);
            if (parts[0] == "Verified" && "Verified".Equals(now) && !"Verified".Equals(d["tutor_verification_status"]))
                text += " " + d["uploader_name"] + " is now a Verified tutor.";
            Success(text, "PendingDocuments.aspx");
        }
    }
}
