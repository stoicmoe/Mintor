public static partial class ErrorMap
{
    static void AddStudentLearningErrors()
    {
        Add(51010, ReturnCode.NotAllowed, "Only students can enroll in courses.");
        Add(51011, ReturnCode.InvalidInput, "This course does not exist. Choose one from the catalog.");
        Add(51012, ReturnCode.Duplicate, "You are already enrolled in this course or have completed it. See it under My learning.");

        Add(51020, ReturnCode.WrongStatus, "You can withdraw only from a course you are currently enrolled in.");

        Add(51030, ReturnCode.NotAllowed, "Your account is not active, so you cannot book sessions. Contact support.");
        Add(51031, ReturnCode.InvalidInput, "This session does not exist. Choose one from the tutor's page.");
        Add(51032, ReturnCode.WrongStatus, "This session has already started or was cancelled. Choose another session.");
        Add(51033, ReturnCode.NotAllowed, "You are not enrolled in this course. Enroll under Courses, then book the session.");
        Add(51034, ReturnCode.Duplicate, "You already booked this session. See it under My upcoming sessions.");
        Add(51035, ReturnCode.LimitExceeded, "All seats in this session are taken. Choose another session.");
        Add(51036, ReturnCode.NotAllowed, "You teach this session yourself, so you cannot book a seat in it.");
        Add(51037, ReturnCode.TimeConflict, "This session overlaps another session you booked. Cancel that one or choose another session.");
        Add(51038, ReturnCode.PaymentCannotBeMade, "This session has no price yet, so it cannot be booked. Choose another session.");
        Add(51039, ReturnCode.PaymentCannotBeMade, "Your wallet balance is less than the price. Top up your wallet and try again.");

        Add(51040, ReturnCode.InvalidInput, "You have no booking in this session any more.");
        Add(51041, ReturnCode.LimitExceeded, "A booking can be cancelled up to 24 hours before the session starts. It is too late for this one.");

        Add(51050, ReturnCode.NotAllowed, "You can give feedback only on a completed session you attended.");
        Add(51060, ReturnCode.NotAllowed, "You can review the tutor only after a completed session you attended.");
        Add(51061, ReturnCode.InvalidInput, "Choose a rating from 1 to 5 stars.");
        Add(51062, ReturnCode.Duplicate, "You already reviewed this session. A review cannot be changed.");

        Add(52090, ReturnCode.NotAllowed, "You can update a student's progress only after they attended a completed session of this course with you.");
        Add(52091, ReturnCode.WrongStatus, "This student has completed the course or withdrawn from it, so the progress cannot change.");
        Add(52092, ReturnCode.InvalidInput, "Progress is a number from 0 to 100.");
        Add(52093, ReturnCode.InvalidInput, "Progress can only go up. Enter a number above the current progress.");
    }
}
