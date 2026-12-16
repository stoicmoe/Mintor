using System;
using System.Data;
using System.Globalization;
using System.Web.UI.WebControls;

namespace Mintor.Student
{
    public partial class Wallet : StudentPage
    {
        decimal held;   // total of Pending session payments, summed while the grid binds

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) LoadWallet();
        }

        protected void btnReview_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid || !ReadAmount(txtAmount.Text, out decimal amount)) return;
            decimal now = Balance();
            confirm.Ask("Add " + Show.Money(amount) + " to your wallet?", "Add " + Show.Money(amount),
                        amount.ToString(CultureInfo.InvariantCulture),
                        "Your available balance goes from " + Show.Money(now) + " to " + Show.Money(now + amount) + ".");
        }

        protected void confirm_Confirmed(object sender, EventArgs e)
        {
            if (!ReadAmount(confirm.Argument, out decimal amount)) return;
            DbResult r = Db.Exec("Top_Up_Wallet", Db.P("@student_id", CurrentUser.Id), Db.P("@amount", amount));
            if (r.Success)
            {
                // Post/Redirect/Get: go back to the wallet with a plain GET, so a reload
                // only reloads the page and never sends the top-up again.
                Success(Show.Money(amount) + " was added. Your available balance is now " +
                        Show.Money(Balance()) + ".", Request.RawUrl);
                return;
            }
            LoadWallet();
            Master.ShowResult(r, "");
        }

        bool ReadAmount(string s, out decimal amount)
        {
            if (Check.Money(s, 0.01m, 1000.00m, out amount)) return true;
            Master.ShowError("Enter an amount above 0.00 and at most 1000.00, like 50.00.");
            return false;
        }

        decimal Balance() =>
            Convert.ToDecimal(Db.Scalar("SELECT dbo.Wallet_Available_Balance(@id)", Db.P("@id", CurrentUser.Id)));

        void LoadWallet()
        {
            lblBalance.Text = Show.Money(Balance());
            held = 0;
            gvStatement.DataSource = Db.Query(
                "SELECT * FROM dbo.My_Wallet_Statement(@id) ORDER BY transaction_date DESC, transaction_id DESC",
                Db.P("@id", CurrentUser.Id));
            gvStatement.DataBind();

            lblHeldTotal.Text = held > 0
                ? "Held for upcoming sessions: " + Show.Money(held) + ". It is released to the tutor when the session is completed."
                : "";
            lblHeldNote.Text = held > 0 ? Show.Money(held) + " is held for upcoming sessions" : "";
        }

        protected void gvStatement_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow) return;
            var r = (DataRowView)e.Row.DataItem;
            string type = (string)r["transaction_type"];
            string status = (string)r["status"];
            decimal amount = Convert.ToDecimal(r["amount"]);

            bool outgoing = type == "Session Payment";
            ((Label)e.Row.FindControl("lblAmount")).Text = (outgoing ? "-" : "+") + Show.Money(amount);

            var lblStatus = (Label)e.Row.FindControl("lblStatus");
            if (outgoing && status == "Pending")
            {
                lblStatus.Text = "Held until the session is completed";
                e.Row.CssClass = "held";
                held += amount;
            }
            else
                lblStatus.Text = status;
        }
    }
}
