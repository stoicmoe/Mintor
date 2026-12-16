public static partial class ErrorMap
{
    static void AddTutorSchedulingErrors()
    {
        Add(52001, ReturnCode.NotAllowed, "Only tutors have availability slots.");
        Add(52002, ReturnCode.InvalidInput, "Choose a day from Monday to Sunday.");
        Add(52003, ReturnCode.InvalidInput, "The slot must end after it starts. Change the start or the end time.");
        Add(52004, ReturnCode.TimeConflict, "This overlaps a slot you already have on that day. Choose other times or remove the old slot first.");

        Add(52010, ReturnCode.InvalidInput, "This slot no longer exists. The timetable below shows your current slots.");
        Add(52011, ReturnCode.TimeConflict, "You still have an upcoming session inside this slot. Cancel it or hand it to a substitute in My schedule, then remove the slot.");

        Add(52020, ReturnCode.NotAllowed, "Only tutors can record an assessment.");
        Add(52021, ReturnCode.InvalidInput, "This course does not exist. Choose one from the list.");
        Add(52022, ReturnCode.InvalidInput, "A score is a whole number from 0 to 100.");
        Add(52023, ReturnCode.Duplicate, "You already passed the assessment for this course, so you do not need another attempt.");

        Add(52030, ReturnCode.InvalidInput, "The hourly rate is more than 0 and at most 500.00.");
        Add(52031, ReturnCode.NotAllowed, "Pass the assessment (60 or more) before you ask to teach this course.");
        Add(52032, ReturnCode.Duplicate, "You already have a pending or approved request for this course.");

        Add(52040, ReturnCode.NotAllowed, "You can change the rate only for a course you are approved to teach.");
        Add(52041, ReturnCode.InvalidInput, "The hourly rate is more than 0 and at most 500.00.");

        Add(52050, ReturnCode.NotAllowed, "Your account is not active, so you cannot create sessions. Contact support.");
        Add(52051, ReturnCode.NotAllowed, "You are not approved to teach this course. See the next step under My teaching courses.");
        Add(52052, ReturnCode.InvalidInput, "The session must start in the future. Choose a later date or time.");
        Add(52053, ReturnCode.InvalidInput, "A session lasts 30 to 180 minutes. Enter a duration in that range.");
        Add(52054, ReturnCode.InvalidInput, "A one-on-one session has 1 seat and a group session has 2 to 20 seats.");
        Add(52055, ReturnCode.InvalidInput, "The session does not fit inside one of your availability slots. Start earlier, shorten it or add a longer slot.");
        Add(52056, ReturnCode.TimeConflict, "You already deliver another session at that time. Choose another start time.");
        Add(52057, ReturnCode.TimeConflict, "You asked for time off on that day. Choose another date.");

        Add(52060, ReturnCode.InvalidInput, "Choose Attended, Absent or Excused.");
        Add(52061, ReturnCode.NotAllowed, "You can mark attendance only in a session you deliver.");
        Add(52062, ReturnCode.WrongStatus, "Attendance can be marked after the session has started and before you complete it.");
        Add(52063, ReturnCode.InvalidInput, "This student is not booked in the session any more. Refresh the page to see the current list.");

        Add(52070, ReturnCode.InvalidInput, "This session does not exist. Choose one from My schedule.");
        Add(52071, ReturnCode.WrongStatus, "This session is already completed or cancelled.");
        Add(52072, ReturnCode.WrongStatus, "This session has not ended yet. Complete it after its end time.");
        Add(52073, ReturnCode.NotAllowed, "You can complete only a session you deliver.");
        Add(52074, ReturnCode.NothingToProcess, "Nobody booked this session, so there is nothing to complete and no payment to release.");
        Add(52075, ReturnCode.WrongStatus, "Mark the attendance of every student first, then complete the session.");

        Add(52080, ReturnCode.InvalidInput, "This session does not exist. Choose one from My schedule.");
        Add(52081, ReturnCode.WrongStatus, "This session has already started, or it is already completed or cancelled, so it cannot be changed.");
        Add(52082, ReturnCode.NotAllowed, "You can cancel only a session you deliver.");
        Add(52083, ReturnCode.NoEligibleTutor, "This tutor can no longer cover the session. Choose another substitute or cancel the session.");
    }
}
