using System;
using Mintor.Shared;

namespace Mintor.Staff
{
    public partial class MyDisputes : AppPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Staff();
            Bind(rptDisputes, Db.Query(
                "SELECT o.*, d.course_name, d.scheduled_start_time FROM OpenDisputes AS o " +
                "JOIN dbo.h_DisputeDetails(@id) AS d ON d.dispute_id = o.dispute_id " +
                "ORDER BY o.submission_date, o.dispute_id", "@id", UserId), pEmpty);
        }
    }
}
