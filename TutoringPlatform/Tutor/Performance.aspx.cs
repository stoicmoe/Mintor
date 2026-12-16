using System;
using System.Data;
using System.Globalization;

namespace Mintor.Tutor
{
    public partial class Performance : TutorPage
    {
        const string DateBox = "yyyy-MM-dd";

        protected void Page_Load(object sender, EventArgs e)
        {
            rating.TutorId = CurrentUser.Id;
            if (IsPostBack) return;
            txtTo.Text = DateTime.Today.ToString(DateBox, CultureInfo.InvariantCulture);
            txtFrom.Text = DateTime.Today.AddDays(-30).ToString(DateBox, CultureInfo.InvariantCulture);
            ShowEarnings();
        }

        protected void btnShow_Click(object sender, EventArgs e)
        {
            if (Page.IsValid) ShowEarnings();
        }

        void ShowEarnings()
        {
            if (!TryDate(txtFrom.Text, out DateTime from) || !TryDate(txtTo.Text, out DateTime to))
            {
                Master.ShowError("Pick both dates from the calendar.");
                return;
            }
            // A one-day period is fine (From = To), so only reject an end before the start.
            if (to < from)
            {
                Master.ShowError("The To date is before the From date. Pick a To date on or after " +
                                 Show.Day(from) + ".");
                return;
            }

            DataRow r = Db.Query("SELECT * FROM dbo.My_Earnings(@id, @from, @to)",
                Db.P("@id", CurrentUser.Id), Db.P("@from", from), Db.P("@to", to)).Rows[0];

            lblPeriod.Text = "From " + Show.Day(from) +
                             " to " + Show.Day(to);
            lblSessions.Text = Convert.ToString(r["completed_sessions"]);
            lblGross.Text = Show.Money(Convert.ToDecimal(r["gross_amount"]));
            lblCommission.Text = Show.Money(Convert.ToDecimal(r["platform_commission"]));
            lblNet.Text = Show.Money(Convert.ToDecimal(r["net_earnings"]));
        }

        static bool TryDate(string s, out DateTime d) =>
            DateTime.TryParseExact((s ?? "").Trim(), DateBox, CultureInfo.InvariantCulture, DateTimeStyles.None, out d);
    }
}
