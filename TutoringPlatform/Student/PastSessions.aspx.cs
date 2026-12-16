using System;
using System.Data;
using System.Linq;
using Mintor.Shared;

namespace Mintor.Student
{
    public partial class PastSessions : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Student();
            DataTable sessions = Db.Query("SELECT * FROM dbo.h_MyPastSessions(@id) ORDER BY waiting_for_review DESC, scheduled_start_time DESC", "@id", UserId);
            Bind(rptSessions, sessions, pEmpty);
            int waiting = sessions.Rows.Cast<DataRow>().Count(r => (bool)r["waiting_for_review"]);
            pWaiting.Visible = waiting > 0;
            litWaiting.Text = Fmt.Count(waiting, "session still waits", "sessions still wait") + " for your review.";
        }
    }
}
