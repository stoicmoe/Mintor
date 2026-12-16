using System;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Web.UI.WebControls;
using Mintor.Shared;

namespace Mintor.Tutor
{
    public partial class CreateSession : AppPage
    {
        private const int WeeksAhead = 8;

        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Tutor();
            if (IsPostBack) return;

            DataTable courses = Db.Query("SELECT * FROM dbo.h_MyTeachingCourses(@id) WHERE approval_status = 'Approved' ORDER BY course_name", "@id", UserId);
            DataTable slots = Db.Query("SELECT * FROM dbo.h_MyAvailability(@id) ORDER BY day_order, start_time", "@id", UserId);

            if (courses.Rows.Count == 0) { ShowMissing("You are not approved to teach a course yet.", "See your next step", "TeachingCourses.aspx"); return; }
            if (slots.Rows.Count == 0) { ShowMissing("You have no availability slots yet, and a session has to fit inside one.", "Add a slot", "MyAvailability.aspx"); return; }

            FillPicker(ddlCourse, courses, "course_id", r => r["course_name"] + " (" + r["language"] + "), " + Fmt.Money(r["hourly_rate"]) + " per hour", null);
            FillPicker(ddlSlot, slots, "slot_no", r => r["day_of_week"] + ", " + Fmt.Time(r["start_time"]) + " to " + Fmt.Time(r["end_time"]), null);
            FillDates();
        }

        private void ShowMissing(string text, string link, string url)
        {
            pnlForm.Visible = false;
            pnlMissing.Visible = true;
            litMissing.Text = text;
            lnkMissing.Text = link;
            lnkMissing.NavigateUrl = url;
        }

        private DataRow Slot()
        {
            return Db.QueryRow("SELECT * FROM dbo.h_MyAvailability(@id) WHERE slot_no = @slot", "@id", UserId, "@slot", Picked(ddlSlot));
        }

        private DateTime SelectedDate { get { return DateTime.ParseExact(ddlDate.SelectedValue, "yyyy-MM-dd", CultureInfo.InvariantCulture); } }

        private void FillDates()
        {
            DataRow slot = Slot();
            if (slot == null) FailAndGo("This slot no longer exists. Choose one of your current slots.", "CreateSession.aspx");

            int daysUntil = ((int)slot["day_order"] % 7 - (int)DateTime.Today.DayOfWeek + 7) % 7;
            if (daysUntil == 0 && DateTime.Now.TimeOfDay >= (TimeSpan)slot["end_time"] - TimeSpan.FromMinutes(30)) daysUntil = 7;

            ddlDate.Items.Clear();
            for (int week = 0; week < WeeksAhead; week++)
            {
                DateTime day = DateTime.Today.AddDays(daysUntil + 7 * week);
                ddlDate.Items.Add(new ListItem(Fmt.Day(day), IsoDate(day)));
            }
            FillStartTimes(slot);
        }

        private void FillStartTimes(DataRow slot)
        {
            string chosen = ddlStart.SelectedValue;
            ddlStart.Items.Clear();
            TimeSpan last = (TimeSpan)slot["end_time"] - TimeSpan.FromMinutes(30);
            for (TimeSpan t = (TimeSpan)slot["start_time"]; t <= last; t += TimeSpan.FromMinutes(15))
                if (SelectedDate + t > DateTime.Now) ddlStart.Items.Add(Fmt.Time(t));
            if (ddlStart.Items.FindByValue(chosen) != null) ddlStart.SelectedValue = chosen;

            string[] busy = Db.Query("SELECT * FROM dbo.My_Schedule(@id, @day, @day) WHERE status = 'Scheduled' ORDER BY scheduled_start_time", "@id", UserId, "@day", SelectedDate)
                .Rows.Cast<DataRow>()
                .Select(r => r["course_name"] + " " + Fmt.Time(r["scheduled_start_time"]) + " to " + Fmt.Time(((DateTime)r["scheduled_start_time"]).AddMinutes((int)r["duration"])))
                .ToArray();
            litDay.Text = ddlStart.Items.Count == 0 ? "This slot is too short for a 30-minute session. Choose another slot."
                : busy.Length == 0 ? "You teach nothing else on " + Fmt.Day(SelectedDate) + "."
                : "You already teach on " + Fmt.Day(SelectedDate) + ": " + string.Join(", ", busy) + ".";
        }

        protected void ddlSlot_Changed(object sender, EventArgs e) { FillDates(); }

        protected void ddlDate_Changed(object sender, EventArgs e)
        {
            DataRow slot = Slot();
            if (slot == null) FailAndGo("This slot no longer exists. Choose one of your current slots.", "CreateSession.aspx");
            FillStartTimes(slot);
        }

        protected void ddlType_Changed(object sender, EventArgs e) { lblCapacity.Visible = ddlType.SelectedValue == "Group"; }

        protected void btnCreate_Click(object sender, EventArgs e)
        {
            int duration, seats = 1;
            bool group = ddlType.SelectedValue == "Group";
            DataRow slot = Slot();
            if (slot == null) { Fail("This slot no longer exists. Open the page again to see your current slots."); return; }
            if (ddlStart.SelectedValue == "") { Fail("This slot has no possible start time on that day. Choose another date or slot."); return; }
            if (!int.TryParse(txtDuration.Text, out duration) || duration < 30 || duration > 180) { Fail("A session lasts 30 to 180 minutes. Enter a duration in that range."); return; }
            if (group && (!int.TryParse(txtCapacity.Text, out seats) || seats < 2 || seats > 20)) { Fail("A group session has 2 to 20 seats. Enter a number in that range."); return; }

            TimeSpan start = TimeSpan.ParseExact(ddlStart.SelectedValue, @"hh\:mm", CultureInfo.InvariantCulture), slotEnd = (TimeSpan)slot["end_time"];
            if (start + TimeSpan.FromMinutes(duration) > slotEnd)
            {
                Fail("A " + duration + "-minute session from " + Fmt.Time(start) + " ends after your slot, which closes at " + Fmt.Time(slotEnd) + ". Start earlier or make it shorter.");
                return;
            }

            DbResult result = Db.ExecProc("Create_Session", "@tutor_id", UserId, "@course_id", Picked(ddlCourse),
                "@scheduled_start_time", SelectedDate + start, "@duration", duration, "@session_type", ddlType.SelectedValue, "@max_capacity", seats);
            if (result.Ok)
            {
                string course = ddlCourse.SelectedItem.Text;
                Success("Your " + course.Substring(0, course.LastIndexOf(" (", StringComparison.Ordinal)) + " session on " + Fmt.When(SelectedDate + start)
                    + " is open for " + Fmt.Count(seats, "student", "students") + " to book.", "MySchedule.aspx?to=" + IsoDate(SelectedDate));
            }
            Fail(result);
        }
    }
}
