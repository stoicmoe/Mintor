using System;
using System.Collections.Generic;
using System.Data;
using Mintor.Shared;

namespace Mintor.Student
{
    public partial class BookSession : AppPage
    {
        private DataRow session;
        private decimal balance, price;

        private string Shortage { get { return "Your wallet balance (" + Fmt.Money(balance) + ") is less than the price (" + Fmt.Money(price) + "). Top up at least " + Fmt.Money(price - balance) + " and try again."; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            Guard.Student();
            session = Db.QueryRow("SELECT * FROM dbo.h_BookableSessions(@id) WHERE session_id = @session", "@id", UserId, "@session", QueryId("session"));
            if (session == null) FailAndGo("This session has started, was cancelled or does not exist. Choose another one.", "FindTutor.aspx");
            if (session["price"] == DBNull.Value) FailAndGo("This session has no price yet, so it cannot be booked. Choose another one.", "FindTutor.aspx");

            balance = (decimal)Db.QueryValue("SELECT dbo.Wallet_Available_Balance(@id)", "@id", UserId);
            price = (decimal)session["price"];

            lnkBack.NavigateUrl = "TutorPage.aspx?tutor=" + session["tutor_id"];
            litCourse.Text = session["course_name"] + " with " + session["tutor_name"];
            litDetails.Text = Fmt.When(session["scheduled_start_time"]) + ", " + session["duration"] + " minutes, " + session["session_type"] + ", " + Fmt.Count((int)session["seats_left"], "seat", "seats") + " left";
            litBalance.Text = Fmt.Money(balance);
            litPrice.Text = Fmt.Money(price);
            litAfter.Text = Fmt.Money(balance - price);
            pShort.Visible = balance < price;
            litShort.Text = Shortage;
            btnBook.Visible = balance >= price;
            if (!IsPostBack) ViewState["ShownPrice"] = price;
        }

        protected void btnBook_Click(object sender, EventArgs e)
        {
            if ((decimal)ViewState["ShownPrice"] != price)
            {
                Fail("The price changed from " + Fmt.Money(ViewState["ShownPrice"]) + " to " + Fmt.Money(price) + " while this page was open. Nothing was booked. Check the new price and confirm again.");
                ViewState["ShownPrice"] = price;
                return;
            }
            DbResult result = Db.ExecProc("Book_Session", "@student_id", UserId, "@session_id", session["session_id"]);
            if (result.Ok)
                Success("Your seat in " + session["course_name"] + " on " + Fmt.When(session["scheduled_start_time"]) + " is booked. " + Fmt.Money(price) + " is held from your wallet until the session is completed.", "UpcomingSessions.aspx");

            var wording = new Dictionary<int, string>();
            if (balance < price) wording[ReturnCode.PaymentCannotBeMade] = Shortage;
            if (result.Code == ReturnCode.TimeConflict) wording[ReturnCode.TimeConflict] = Overlap();
            Fail(result, wording);
        }

        private string Overlap()
        {
            DateTime start = (DateTime)session["scheduled_start_time"], end = start.AddMinutes((int)session["duration"]);
            DataRow other = Db.QueryRow("SELECT TOP 1 * FROM dbo.My_Upcoming_Sessions(@id) WHERE scheduled_start_time < @end AND DATEADD(MINUTE, duration, scheduled_start_time) > @start ORDER BY scheduled_start_time",
                "@id", UserId, "@start", start, "@end", end);
            return "This session overlaps " + (other == null ? "another session you booked" : "your " + other["course_name"] + " session on " + Fmt.When(other["scheduled_start_time"])) + ". Cancel that one or choose another session.";
        }
    }
}
