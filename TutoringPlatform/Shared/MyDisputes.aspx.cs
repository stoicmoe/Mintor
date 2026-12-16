using System;
using System.Data;

namespace Mintor.Shared
{
    public partial class MyDisputes : AppPage
    {
        private DataTable documents;

        protected DataView EvidenceOf(object disputeId)
        {
            return new DataView(documents, "dispute_id = " + disputeId, "document_id", DataViewRowState.CurrentRows);
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.StudentOrTutor();

            DataRow selected = null;
            if (QueryId("evidence") > 0)
            {
                selected = Db.QueryRow("SELECT * FROM dbo.h_MyDisputes(@id) WHERE dispute_id = @dispute AND status <> 'Resolved'",
                    "@id", UserId, "@dispute", QueryId("evidence"));
                if (selected == null) FailAndGo("You can add evidence only to your own disputes that are not resolved yet.", "MyDisputes.aspx");
            }
            pnlEvidence.Visible = selected != null;
            if (selected != null)
                litEvidence.Text = "Add evidence to your " + ((string)selected["category"]).ToLowerInvariant() + " dispute of " + Fmt.Day(selected["submission_date"]);

            if (IsPostBack) return;
            documents = Db.Query("SELECT * FROM dbo.h_MyDocuments(@id) WHERE dispute_id IS NOT NULL", "@id", UserId);
            Bind(rptDisputes, Db.Query("SELECT * FROM dbo.h_MyDisputes(@id) ORDER BY dispute_id DESC", "@id", UserId), pEmpty);
        }

        protected void btnUpload_Click(object sender, EventArgs e)
        {
            string problem = ucUpload.Check();
            if (problem != null) { Fail(problem); return; }

            DbResult result = ucUpload.Save(UserId, "Dispute Evidence", QueryId("evidence"));
            if (result.Ok) Success("Your evidence is attached. The person handling the dispute can open it now.", "MyDisputes.aspx");
            Fail(result);
        }
    }
}
