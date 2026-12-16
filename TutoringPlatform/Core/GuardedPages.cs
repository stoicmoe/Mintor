using System;
using System.Web;

public abstract class GuardedPage : AppPage
{
    protected abstract bool Allowed();

    protected override void OnInit(EventArgs e)
    {
        if (!CurrentUser.IsSignedIn) { Response.Redirect("~/Account/Login.aspx", true); return; }
        if (!Allowed()) { Response.Redirect("~/" + CurrentUser.Type + "/Home.aspx", true); return; }
        Response.Cache.SetCacheability(HttpCacheability.NoCache);
        Response.Cache.SetNoStore();
        base.OnInit(e);
    }
}

public class StudentPage : GuardedPage { protected override bool Allowed() => CurrentUser.Type == "Student"; }
public class TutorPage   : GuardedPage { protected override bool Allowed() => CurrentUser.Type == "Tutor"; }
public class StaffPage   : GuardedPage { protected override bool Allowed() => CurrentUser.Type == "Staff"; }
public class AnySignedInPage : GuardedPage { protected override bool Allowed() => true; }
