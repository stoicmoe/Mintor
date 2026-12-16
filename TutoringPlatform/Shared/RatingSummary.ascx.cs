using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Web.UI;

namespace Mintor.Shared
{
    public partial class RatingSummary : UserControl
    {
        // Set by the page that hosts the control. It's an ID the server already
        // trusts (CurrentUser.Id, or a tutor the student picked from a list).
        public int TutorId { get; set; }

        protected override void OnPreRender(EventArgs e)
        {
            base.OnPreRender(e);
            DataTable t = Db.Query("SELECT * FROM dbo.My_Rating_Summary(@id)", Db.P("@id", TutorId));
            DataRow r = t.Rows[0];
            int total = Convert.ToInt32(r["reviews_count"]);

            pnlNone.Visible = total == 0;
            pnlRating.Visible = total > 0;
            if (total == 0) return;

            lblAvg.Text = Convert.ToDecimal(r["avg_rating"]).ToString("0.00", CultureInfo.InvariantCulture);
            lblCount.Text = "(" + total + (total == 1 ? " review)" : " reviews)");

            var rows = new List<object>();
            string[] cols = { "five_star", "four_star", "three_star", "two_star", "one_star" };
            for (int i = 0; i < 5; i++)
            {
                int n = Convert.ToInt32(r[cols[i]]);
                rows.Add(new { Label = (5 - i) + (i == 4 ? " star" : " stars"), Count = n, Percent = n * 100 / total });
            }
            rptStars.DataSource = rows;
            rptStars.DataBind();
        }
    }
}
