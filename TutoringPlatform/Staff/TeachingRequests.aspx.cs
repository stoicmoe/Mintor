using System;
using System.Data;
using System.Web.UI.WebControls;

namespace Mintor.Staff
{
    public partial class TeachingRequests : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.SupportAgent();
            if (!IsPostBack)
                Bind(rptRequests, Db.Query("SELECT * FROM dbo.h_TeachingRequestEligibility ORDER BY can_be_approved DESC, tutor_name, course_name"), pEmpty);
        }

        private DataRow Find(string argument)
        {
            string[] ids = argument.Split('|');
            DataRow r = Db.QueryRow("SELECT * FROM dbo.h_TeachingRequestEligibility WHERE tutor_id = @t AND course_id = @c",
                "@t", int.Parse(ids[0]), "@c", int.Parse(ids[1]));
            if (r == null) FailAndGo("This request was already reviewed. The list below is up to date.", "TeachingRequests.aspx");
            return r;
        }

        protected void rptRequests_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            DataRow r = Find((string)e.CommandArgument);
            bool approve = e.CommandName == "Approved";
            ucConfirm.Ask((approve ? "Approve " : "Reject ") + r["tutor_name"] + " for " + r["course_name"] + "?",
                approve ? "Approve request" : "Reject request", e.CommandName + "|" + e.CommandArgument,
                approve ? r["tutor_name"] + " can create " + r["course_name"] + " sessions at " + Fmt.Money(r["hourly_rate"]) + " per hour."
                        : r["tutor_name"] + " cannot teach " + r["course_name"] + " until they ask again.",
                "This decision cannot be changed later.");
            pnlList.Visible = false;
        }

        protected void ucConfirm_Cancelled(object sender, EventArgs e) { pnlList.Visible = true; }

        protected void ucConfirm_Confirmed(object sender, EventArgs e)
        {
            pnlList.Visible = true;
            string[] parts = ucConfirm.Argument.Split('|');
            DataRow r = Find(parts[1] + "|" + parts[2]);
            DbResult result = Db.ExecProc("Review_Teaching_Request", "@tutor_id", r["tutor_id"], "@course_id", r["course_id"],
                "@support_agent_id", UserId, "@decision", parts[0]);
            if (result.Ok)
                Success(parts[0] == "Approved"
                    ? r["tutor_name"] + " can now teach " + r["course_name"] + "."
                    : "The request of " + r["tutor_name"] + " to teach " + r["course_name"] + " was rejected.", "TeachingRequests.aspx");
            Fail(result);
        }
    }
}
