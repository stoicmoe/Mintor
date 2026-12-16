using System;
using System.Data;
using System.Web.UI.WebControls;
using Mintor.Shared;

namespace Mintor.Tutor
{
    public partial class MyAvailability : AppPage
    {
        private DataTable slots;

        protected DataView SlotsOf(string day)
        {
            return new DataView(slots, "day_of_week = '" + day + "'", "start_time", DataViewRowState.CurrentRows);
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Tutor();
            if (IsPostBack) return;
            slots = Db.Query("SELECT * FROM dbo.h_MyAvailability(@id)", "@id", UserId);
            rptDays.DataSource = new[] { "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday" };
            rptDays.DataBind();
        }

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            TimeSpan start, end;
            if (!TryTime(txtStart, out start) || !TryTime(txtEnd, out end)) { Fail("Choose a start time and an end time."); return; }
            if (end <= start) { Fail("The slot must end after it starts. Choose an end time after " + Fmt.Time(start) + "."); return; }

            DbResult result = Db.ExecProc("Add_Availability_Slot", "@tutor_id", UserId, "@day_of_week", ddlDay.SelectedValue, "@start_time", start, "@end_time", end);
            if (result.Ok) Success("You are now available on " + ddlDay.SelectedValue + " from " + Fmt.Time(start) + " to " + Fmt.Time(end) + ".", "MyAvailability.aspx");
            Fail(result);
        }

        protected void rptSlots_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            DbResult result = Db.ExecProc("Remove_Availability_Slot", "@tutor_id", UserId, "@slot_no", int.Parse((string)e.CommandArgument));
            if (result.Ok) Success("The slot was removed.", "MyAvailability.aspx");
            Fail(result);
        }
    }
}
