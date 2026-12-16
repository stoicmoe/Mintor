using System;
using Mintor.Shared;

namespace Mintor.Tutor
{
    public partial class MyDocuments : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Tutor();
            if (IsPostBack) return;

            bool verified = "Verified".Equals(Db.QueryValue("SELECT verification_status FROM TutorProfiles WHERE tutor_id = @id", "@id", UserId));
            litStatus.Text = verified
                ? "You are a verified tutor."
                : "You are not verified yet. Upload your tutor certification, and you become verified when a Support Agent accepts it.";

            Bind(rptDocuments, Db.Query("SELECT * FROM dbo.h_MyDocuments(@id) WHERE dispute_id IS NULL ORDER BY document_id DESC", "@id", UserId), pEmpty);
        }

        protected void btnUpload_Click(object sender, EventArgs e)
        {
            string problem = ucUpload.Check();
            if (problem != null) { Fail(problem); return; }

            DbResult result = ucUpload.Save(UserId, ddlType.SelectedValue, null);
            if (result.Ok) Success("Your " + ddlType.SelectedValue + " was uploaded. A Support Agent will check it, and the status below changes when they decide.", "MyDocuments.aspx");
            Fail(result);
        }
    }
}
