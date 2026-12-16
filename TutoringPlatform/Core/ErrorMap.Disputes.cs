public static partial class ErrorMap
{
    static void AddDisputeErrors()
    {
        Add(53020, ReturnCode.NotAllowed, "Only an active Support Agent can escalate a dispute.");
        Add(53021, ReturnCode.WrongStatus, "This dispute is no longer open or no longer assigned to you. Go back to My disputes to see your current list.");
        Add(53022, ReturnCode.NothingToProcess, "There is no active Team Lead to escalate to right now. Resolve the dispute yourself or try again later.");

        Add(53080, ReturnCode.InvalidInput, "This dispute does not exist. Choose one from My disputes.");
        Add(53081, ReturnCode.WrongStatus, "This dispute is already resolved, so there is nothing left to do.");
        Add(53082, ReturnCode.NotAllowed, "Only the Support Agent this dispute is assigned to can resolve it.");
        Add(53083, ReturnCode.NotAllowed, "This dispute was escalated, so only its Team Lead can resolve it.");
        Add(53084, ReturnCode.InvalidInput, "A refund cannot be negative. Enter 0 or leave it empty to resolve without a refund.");
        Add(53085, ReturnCode.LimitExceeded, "A Support Agent can refund at most 200.00. Enter a smaller amount or escalate the dispute to a Team Lead.");
        Add(53086, ReturnCode.NothingToProcess, "This dispute has no session payment linked to it, so there is nothing to refund. Resolve it without a refund.");
        Add(53087, ReturnCode.LimitExceeded, "The refund is more than what is left of the payment. Enter an amount up to the largest refund shown.");

        Add(54001, ReturnCode.NotAllowed, "Only students and tutors can raise disputes.");
        Add(54002, ReturnCode.NotAllowed, "Your account is not active, so you cannot raise disputes. Contact support.");
        Add(54003, ReturnCode.InvalidInput, "Choose what the dispute is about: Payment, Conduct or Quality.");
        Add(54004, ReturnCode.InvalidInput, "Describe what happened so that staff can look into it.");
        Add(54005, ReturnCode.InvalidInput, "A payment dispute needs a payment. Pick the payment from the list.");
        Add(54006, ReturnCode.NotAllowed, "You can only raise a dispute about a session you booked or delivered. Pick one from the list.");
        Add(54007, ReturnCode.NotAllowed, "You can only dispute one of your own payments. Pick one from the list.");
        Add(54008, ReturnCode.NothingToProcess, "There is no active Team Lead to handle this dispute right now. Nothing was saved, so try again later.");
        Add(54009, ReturnCode.NothingToProcess, "There is no active Support Agent to handle this dispute right now. Nothing was saved, so try again later.");

        Add(54020, ReturnCode.NotAllowed, "We could not find your account. Log out, log in again and retry.");
        Add(54021, ReturnCode.InvalidInput, "Choose the type of the document from the list.");
        Add(54022, ReturnCode.InvalidInput, "Choose a file to upload.");
        Add(54023, ReturnCode.InvalidInput, "This file is empty. Choose another file.");
        Add(54024, ReturnCode.NotAllowed, "You can only add evidence to a dispute you raised. Pick one from My disputes.");
        Add(54025, ReturnCode.InvalidInput, "Only dispute evidence can be attached to a dispute.");
    }
}
