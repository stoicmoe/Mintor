using System.Web;

public static class CurrentUser
{
    static System.Web.SessionState.HttpSessionState S => HttpContext.Current.Session;

    public static bool IsSignedIn => S != null && S["UserId"] != null;
    public static int Id => (int)S["UserId"];
    public static string Type => S["UserType"] as string;
    public static string StaffRole => S["StaffRole"] as string;
    public static string Name => S["DisplayName"] as string;
    public static bool IsPeerTutor => (S["IsPeerTutor"] as bool?) == true;
    public static bool IsAdmin => Type == "Staff" && StaffRole == "Admin";

    public static void SignIn(int id, string type, string staffRole, string name, bool isPeerTutor)
    {
        S["UserId"] = id; S["UserType"] = type; S["StaffRole"] = staffRole;
        S["DisplayName"] = name; S["IsPeerTutor"] = isPeerTutor;
    }

    public static void SwitchType(string type) { S["UserType"] = type; }

    public static void SignOut() { S.Clear(); S.Abandon(); }
}
