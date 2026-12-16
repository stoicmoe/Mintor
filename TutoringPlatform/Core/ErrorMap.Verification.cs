public static partial class ErrorMap
{
    static void AddVerificationErrors()
    {
        Add(53001, NotAllowed,  "Only an active Support Agent can check documents.");
        Add(53002, Invalid,     "Choose Verify or Reject.");
        Add(53003, WrongStatus, "This document was already checked or no longer exists. The list below is up to date.");

        Add(53010, NotAllowed,  "Only an active Support Agent can review teaching requests.");
        Add(53011, Invalid,     "Choose Approve or Reject.");
        Add(53012, WrongStatus, "This request was already reviewed. The list below is up to date.");
        Add(53013, NotAllowed,  "The tutor has not passed the assessment for this course yet, so the request cannot be approved. Reject it or wait.");
        Add(53014, NotAllowed,  "The tutor is not verified and has not completed this course, so the request cannot be approved yet.");

        Add(53030, NotAllowed,  "Only an active Team Lead can create staff accounts.");
        Add(53031, Invalid,     "Choose the role: Support Agent or Team Lead.");
        Add(53032, Invalid,     "Fill in the first name, last name, username, password and email.");
        Add(53033, Invalid,     "The date of birth cannot be in the future. Check the date.");
        Add(53034, Duplicate,   "That username is taken. Choose another one.");
        Add(53035, Duplicate,   "That email is already registered. Use another email.");

        Add(53040, NotAllowed,  "Only an active Team Lead can review time-off requests.");
        Add(53041, Invalid,     "Choose Approve or Reject.");
        Add(53042, WrongStatus, "This request was already reviewed. The list below is up to date.");

        Add(53050, NotAllowed,  "Only an active Team Lead can suspend accounts.");
        Add(53051, NotAllowed,  "Staff accounts cannot be suspended.");
        Add(53052, WrongStatus, "This account is not active any more, so it cannot be suspended.");
        Add(53060, NotAllowed,  "Only an active Team Lead can reactivate accounts.");
        Add(53061, WrongStatus, "This account is not suspended, so there is nothing to reactivate.");

        Add(53070, NotAllowed,  "Only an active Team Lead can add courses.");
        Add(53071, Invalid,     "Fill in the course name, subject and language.");
        Add(53072, Duplicate,   "A course with this name already exists in this language. Change the name or the language.");

        Add(52100, NotAllowed,  "Only tutors can ask for time off.");
        Add(52101, Invalid,     "The time off must start today or later. Choose another start date.");
        Add(52102, Invalid,     "The end date must be on or after the start date.");
        Add(52103, Conflict,    "You already asked for time off in part of this period. Choose dates that do not overlap.");

        Add(51070, NotAllowed,  "You can apply only for a course you have completed. See My learning.");
        Add(51071, Duplicate,   "You already have a pending or approved request to teach this course.");
        Add(51072, Invalid,     "The hourly rate is more than 0 and at most 500.00.");

        Add(59001, Invalid,     "The new Support Agent could not be found, so no Team Lead was saved.");
        Add(59002, Invalid,     "Choose a Team Lead from the list.");
    }
}
