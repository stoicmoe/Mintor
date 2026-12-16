using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

public class AppPage : Page
{
    protected int UserId => CurrentUser.Id;
    protected string UserType => CurrentUser.Type;
    protected bool IsTeamLead => CurrentUser.StaffRole == "TeamLead" || CurrentUser.IsAdmin;

    void Banner(string text, bool ok) => ((Mintor.SiteMaster)Master).ShowBanner(text, ok);

    protected void Success(string text, string url)
    {
        Session["Flash"] = text; Session["FlashOk"] = true;
        Response.Redirect(url, true);
    }

    protected void Fail(string text) => Banner(text, false);

    protected void Fail(DbResult result, IDictionary<int, string> wording = null) =>
        Banner(Messages.For(result, wording), false);

    protected void FailAndGo(string text, string url)
    {
        Session["Flash"] = text; Session["FlashOk"] = false;
        Response.Redirect(url, true);
    }

    protected int QueryId(string name) => int.TryParse(Request.QueryString[name], out int id) ? id : 0;

    protected static bool TryDate(TextBox box, out DateTime value) =>
        DateTime.TryParseExact(box.Text.Trim(), "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out value);

    protected static bool TryTime(TextBox box, out TimeSpan value) =>
        TimeSpan.TryParseExact(box.Text.Trim(), new[] { @"hh\:mm", @"hh\:mm\:ss", @"h\:mm" }, CultureInfo.InvariantCulture, out value);

    protected static bool TryMoney(TextBox box, out decimal value) =>
        decimal.TryParse(box.Text.Trim(), NumberStyles.Number, CultureInfo.InvariantCulture, out value);

    protected static string IsoDate(DateTime d) => d.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);

    protected static void FillPicker(DropDownList ddl, DataTable rows, string valueColumn, Func<DataRow, string> text, string prompt)
    {
        ddl.Items.Clear();
        if (prompt != null) ddl.Items.Add(new ListItem(prompt, ""));
        foreach (DataRow r in rows.Rows)
            ddl.Items.Add(new ListItem(text(r), Convert.ToString(r[valueColumn], CultureInfo.InvariantCulture)));
    }

    protected static int Picked(DropDownList ddl) => int.TryParse(ddl.SelectedValue, out int id) ? id : 0;

    protected static void Bind(Repeater repeater, DataTable rows, Control empty)
    {
        repeater.DataSource = rows;
        repeater.DataBind();
        repeater.Visible = rows.Rows.Count > 0;
        if (empty != null) empty.Visible = rows.Rows.Count == 0;
    }
}

public static class Guard
{
    static void Require(bool allowed)
    {
        var ctx = HttpContext.Current;
        if (!CurrentUser.IsSignedIn) { ctx.Response.Redirect("~/Account/Login.aspx", true); return; }
        if (!allowed) { ctx.Response.Redirect("~/" + CurrentUser.Type + "/Home.aspx", true); return; }
        ctx.Response.Cache.SetCacheability(HttpCacheability.NoCache);   // Back after Log out shows nothing private
        ctx.Response.Cache.SetNoStore();
    }

    public static void Student() => Require(CurrentUser.IsSignedIn && CurrentUser.Type == "Student");
    public static void Tutor() => Require(CurrentUser.IsSignedIn && CurrentUser.Type == "Tutor");
    public static void Staff() => Require(CurrentUser.IsSignedIn && CurrentUser.Type == "Staff");
    public static void TeamLead() => Require(CurrentUser.IsSignedIn && CurrentUser.Type == "Staff" && (CurrentUser.StaffRole == "TeamLead" || CurrentUser.IsAdmin));
    public static void SupportAgent() => Require(CurrentUser.IsSignedIn && CurrentUser.Type == "Staff" && (CurrentUser.StaffRole == "SupportAgent" || CurrentUser.IsAdmin));
    public static void Admin() => Require(CurrentUser.IsSignedIn && CurrentUser.IsAdmin);
    public static void StudentOrTutor() => Require(CurrentUser.IsSignedIn && (CurrentUser.Type == "Student" || CurrentUser.Type == "Tutor"));
}

public static class Fmt
{
    static readonly CultureInfo Inv = CultureInfo.InvariantCulture;
    static bool Empty(object v) => v == null || v == DBNull.Value;

    public static string When(object v) => Empty(v) ? "-" : Convert.ToDateTime(v).ToString("dd/MM/yyyy HH:mm", Inv);
    public static string Day(object v) => Empty(v) ? "-" : Convert.ToDateTime(v).ToString("dd/MM/yyyy", Inv);

    public static string Time(object v)
    {
        if (Empty(v)) return "-";
        if (v is TimeSpan t) return t.ToString(@"hh\:mm", Inv);
        return Convert.ToDateTime(v).ToString("HH:mm", Inv);
    }

    public static string Money(object v) => Empty(v) ? "-" : Convert.ToDecimal(v).ToString("0.00", Inv);
    public static string Number(object v) => Empty(v) ? "0" : Convert.ToDecimal(v).ToString("0.##", Inv);
    public static string Text(object v) => Empty(v) || string.IsNullOrWhiteSpace(v.ToString()) ? "-" : v.ToString();
    public static string Count(int n, string one, string many) => n + " " + (n == 1 ? one : many);

    public static string Span(int minutes)
    {
        if (minutes < 60) return Count(Math.Max(minutes, 0), "minute", "minutes");
        int h = minutes / 60, m = minutes % 60;
        return Count(h, "hour", "hours") + (m == 0 ? "" : " " + Count(m, "minute", "minutes"));
    }

    public static string FileSize(object v)
    {
        if (Empty(v)) return "-";
        double b = Convert.ToDouble(v);
        if (b < 1024) return b + " B";
        if (b < 1024 * 1024) return (b / 1024).ToString("0", Inv) + " KB";
        return (b / 1024 / 1024).ToString("0.0", Inv) + " MB";
    }

    public static string Badge(object status)
    {
        switch (Empty(status) ? "" : status.ToString())
        {
            case "Verified": case "Approved": case "Completed": case "Resolved": case "Attended":
            case "Pass": case "Active":
                return "badge good";
            case "Rejected": case "Cancelled": case "Fail": case "Absent": case "Suspended": case "Withdrawn":
            case "Missing Payment": case "Missing Refund": case "Unreleased Payment":
                return "badge bad";
            case "Pending": case "Open": case "Escalated": case "Unverified": case "Excused":
                return "badge wait";
            default:
                return "badge";
        }
    }
}
