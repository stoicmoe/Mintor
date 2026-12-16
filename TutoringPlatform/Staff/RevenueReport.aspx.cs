using System;
using System.Data;
using System.Linq;
using Mintor.Shared;

namespace Mintor.Staff
{
    public partial class RevenueReport : AppPage
    {
        private DataTable report;

        protected decimal Total(string column) { return report.Rows.Cast<DataRow>().Sum(r => Convert.ToDecimal(r[column])); }

        protected int Share(object revenue)
        {
            decimal total = Total("gross_revenue");
            return total == 0 ? 0 : (int)Math.Round(100 * (decimal)revenue / total);
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Staff();
            if (IsPostBack) return;
            txtFrom.Text = IsoDate(DateTime.Today.AddDays(-30));
            txtTo.Text = IsoDate(DateTime.Today);
            ShowReport(DateTime.Today.AddDays(-30), DateTime.Today);
        }

        protected void btnShow_Click(object sender, EventArgs e)
        {
            DateTime from, to;
            pnlReport.Visible = false;
            if (!TryDate(txtFrom, out from) || !TryDate(txtTo, out to)) { Fail("Choose a start date and an end date."); return; }
            if (to < from) { Fail("The period ends before it starts. Choose an end date on or after " + Fmt.Day(from) + "."); return; }
            ShowReport(from, to);
        }

        private void ShowReport(DateTime from, DateTime to)
        {
            report = Db.Query("SELECT * FROM dbo.Revenue_Report(@from, @to) ORDER BY gross_revenue DESC, subject_category", "@from", from, "@to", to);
            pnlReport.Visible = true;
            Bind(rptSubjects, report, null);
            decimal total = Total("gross_revenue");
            litAnswer.Text = total == 0
                ? "No money came in from completed sessions between " + Fmt.Day(from) + " and " + Fmt.Day(to) + "."
                : report.Rows[0]["subject_category"] + " brings in the most, " + Fmt.Money(report.Rows[0]["gross_revenue"]) + " of " + Fmt.Money(total)
                    + ". The platform keeps " + Fmt.Money(Total("platform_commission")) + ".";
        }
    }
}
