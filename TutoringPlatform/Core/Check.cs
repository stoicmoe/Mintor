// Why not "Validate"? Every page inherits System.Web.UI.Page, which already
// has a method called Validate(). Inside a page, "Validate.Money(...)" would
// find that method instead of our class and fail to compile.
using System;
using System.Globalization;
using System.Text.RegularExpressions;

public static class Check
{
    public static bool Required(string s) => !string.IsNullOrWhiteSpace(s);

    public static bool Money(string s, decimal min, decimal max, out decimal value) =>
        decimal.TryParse(s, NumberStyles.Number, CultureInfo.InvariantCulture, out value)
        && value >= min && value <= max;

    public static bool WholeNumber(string s, int min, out int value) =>
        int.TryParse(s, out value) && value >= min;

    public static bool Email(string s) =>
        Required(s) && Regex.IsMatch(s.Trim(), @"^[^@\s]+@[^@\s]+\.[^@\s]+$");

    public static bool Phone(string s) =>
        Required(s) && Regex.IsMatch(s.Trim(), @"^\+?[0-9]{7,15}$");

    public static bool EndAfterStart(DateTime start, DateTime end) => end > start;

    public static bool NotInPast(DateTime when) => when >= DateTime.Now;

}

public static class Show
{
    public static string Money(decimal amount) => amount.ToString("0.00", CultureInfo.InvariantCulture);
    public static string Date(DateTime d) => d.ToString("dd/MM/yyyy HH:mm", CultureInfo.InvariantCulture);
    public static string Day(DateTime d) => d.ToString("dd/MM/yyyy", CultureInfo.InvariantCulture);
}
