using System;
using System.Data;
using System.Linq;
using Mintor.Shared;

namespace Mintor.Staff
{
    public partial class TeamWorkload : AppPage
    {
        private int loadLimit = 3, dayLimit = 7;

        protected bool IsOverloaded(object unresolved) { return (int)unresolved >= loadLimit; }
        protected bool IsLate(object days) { return (int)days >= dayLimit; }

        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.TeamLead();
            if (!IsPostBack) ShowWorkload();
        }

        protected void btnApply_Click(object sender, EventArgs e)
        {
            if (!int.TryParse(txtLoad.Text, out loadLimit) || loadLimit < 1 || !int.TryParse(txtDays.Text, out dayLimit) || dayLimit < 1)
            {
                Fail("Enter whole numbers from 1 for both limits.");
                return;
            }
            ShowWorkload();
        }

        private void ShowWorkload()
        {
            DataTable staff = Db.Query("SELECT *, open_disputes + escalated_disputes AS unresolved FROM StaffWorkload ORDER BY unresolved DESC, staff_name");
            DataTable disputes = Db.Query("SELECT * FROM OpenDisputes ORDER BY days_open DESC, dispute_id");
            Bind(rptStaff, staff, null);
            Bind(rptDisputes, disputes, null);

            string[] busy = staff.Rows.Cast<DataRow>().Where(r => IsOverloaded(r["unresolved"])).Select(r => (string)r["staff_name"]).ToArray();
            int late = disputes.Rows.Cast<DataRow>().Count(r => IsLate(r["days_open"]));
            litLoad.Text = busy.Length == 0
                ? "Nobody has " + loadLimit + " or more unresolved disputes."
                : string.Join(", ", busy) + (busy.Length == 1 ? " has " : " have ") + loadLimit + " or more unresolved disputes.";
            litWait.Text = late == 0
                ? "No unresolved dispute has waited " + dayLimit + " days or more."
                : Fmt.Count(late, "dispute has", "disputes have") + " waited " + dayLimit + " days or more.";
        }
    }
}
