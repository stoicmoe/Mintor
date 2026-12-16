// Called SiteMenu, not Menu, because ASP.NET already has a Menu control.
// The side menu AND the tiles on each home page come from these lists.
using System.Collections.Generic;
using System.Text;
using System.Web;
using System.Web.UI;

public class MenuLink
{
    public string Text, Url, Icon, StaffRole;
    public MenuLink(string text, string url, string icon, string staffRole = null)
    { Text = text; Url = url; Icon = icon; StaffRole = staffRole; }
}

public static class SiteMenu
{
    public static readonly List<MenuLink> Student = new List<MenuLink>
    {
        new MenuLink("Home",              "~/Student/Home.aspx",             "◈"),
        new MenuLink("My wallet",         "~/Student/Wallet.aspx",           "◎"),
        new MenuLink("Courses",           "~/Student/Courses.aspx",          "▤"),
        new MenuLink("My learning",       "~/Student/MyLearning.aspx",       "◔"),
        new MenuLink("Find a tutor",      "~/Student/FindTutor.aspx",        "⌕"),
        new MenuLink("Upcoming sessions", "~/Student/UpcomingSessions.aspx", "◷"),
        new MenuLink("Past sessions",     "~/Student/PastSessions.aspx",     "★"),
        new MenuLink("Become a tutor",    "~/Student/PeerTutor.aspx",        "⇪"),
        new MenuLink("Disputes",          "~/Shared/MyDisputes.aspx",        "⚑"),
        new MenuLink("My account",        "~/Account/MyAccount.aspx",        "⚙"),
    };

    public static readonly List<MenuLink> Tutor = new List<MenuLink>
    {
        new MenuLink("Home",              "~/Tutor/Home.aspx",               "◈"),
        new MenuLink("My schedule",       "~/Tutor/MySchedule.aspx",         "◷"),
        new MenuLink("Create session",    "~/Tutor/CreateSession.aspx",      "＋"),
        new MenuLink("Availability",      "~/Tutor/MyAvailability.aspx",     "▦"),
        new MenuLink("Teaching courses",  "~/Tutor/TeachingCourses.aspx",    "▤"),
        new MenuLink("My students",       "~/Tutor/MyStudents.aspx",         "◔"),
        new MenuLink("Time off",          "~/Tutor/TimeOff.aspx",            "☾"),
        new MenuLink("My documents",      "~/Tutor/MyDocuments.aspx",        "⎘"),
        new MenuLink("My performance",    "~/Tutor/Performance.aspx",        "↗"),
        new MenuLink("Disputes",          "~/Shared/MyDisputes.aspx",        "⚑"),
        new MenuLink("My account",        "~/Account/MyAccount.aspx",        "⚙"),
    };

    public static readonly List<MenuLink> Staff = new List<MenuLink>
    {
        new MenuLink("Home",              "~/Staff/Home.aspx",               "◈"),
        new MenuLink("Manage users",      "~/Staff/ManageUsers.aspx",        "",  "Admin"),
        new MenuLink("Pending documents", "~/Staff/PendingDocuments.aspx",   "⎘", "SupportAgent"),
        new MenuLink("Teaching requests", "~/Staff/TeachingRequests.aspx",   "✓", "SupportAgent"),
        new MenuLink("My disputes",       "~/Staff/MyDisputes.aspx",         "⚑"),
        new MenuLink("Users",             "~/Staff/Users.aspx",              "◉", "TeamLead"),
        new MenuLink("Create staff",      "~/Staff/CreateStaff.aspx",        "＋", "TeamLead"),
        new MenuLink("Course catalog",    "~/Staff/CourseCatalog.aspx",      "▤", "TeamLead"),
        new MenuLink("Time-off requests", "~/Staff/TimeOffRequests.aspx",    "☾", "TeamLead"),
        new MenuLink("Team workload",     "~/Staff/TeamWorkload.aspx",       "▥", "TeamLead"),
        new MenuLink("Revenue",           "~/Staff/RevenueReport.aspx",      "↗"),
        new MenuLink("Tutors and courses","~/Staff/TutorsAndCourses.aspx",   "★"),
        new MenuLink("My account",        "~/Account/MyAccount.aspx",        "⚙"),
    };

    public static IEnumerable<MenuLink> For(string userType, string staffRole)
    {
        var list = userType == "Student" ? Student : userType == "Tutor" ? Tutor : Staff;
        foreach (var l in list)
            if (l.StaffRole == null || l.StaffRole == staffRole || staffRole == "Admin")
                yield return l;
    }

    public static string TilesHtml(Control page)
    {
        var sb = new StringBuilder();
        foreach (var l in For(CurrentUser.Type, CurrentUser.StaffRole))
        {
            if (l.Text == "Home" || l.Text == "My account") continue;
            sb.Append("<a class=\"tile\" href=\"").Append(HttpUtility.HtmlAttributeEncode(page.ResolveUrl(l.Url))).Append("\">")
              .Append("<span>").Append(HttpUtility.HtmlEncode(l.Text)).Append("</span></a>");
        }
        return sb.ToString();
    }
}
