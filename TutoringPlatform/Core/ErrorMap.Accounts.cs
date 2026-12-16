public static partial class ErrorMap
{
    static void AddAccountErrors()
    {
        Add(50001, Invalid,   "Fill in your first name, last name, username, password and email.");
        Add(50002, Invalid,   "Your date of birth can't be in the future. Check the date and try again.");
        Add(50003, Duplicate, "That username is taken. Choose another one.");
        Add(50004, Duplicate, "That email is already registered. Log in instead, or use another email.");
        Add(50005, Invalid,   "Years of experience must be a whole number, 0 or more.");
        Add(50006, Invalid,   "Your hourly rate must be above 0.00, like 150.00.");
        Add(50010, NotAllowed,"We couldn't find your account. Log out and log in again.");
        Add(50011, Invalid,   "Enter a phone number.");
        Add(50012, Duplicate, "This phone number is already on your account.");
        Add(51001, NotAllowed,"Your wallet couldn't be found. Contact support.");
        Add(51002, Invalid,   "Enter an amount above 0.00 and at most 1000.00.");
        Add(59101, NotAllowed,"Only the admin can delete users.");
        Add(59102, Invalid,   "This user no longer exists.");
        Add(59103, NotAllowed,"The admin account can't be deleted.");
        Add(59201, NotAllowed,"We couldn't find your account. Log out and log in again.");
        Add(59202, Invalid,   "Choose a picture first.");
        Add(59203, Nothing,   "You have no profile picture to remove.");
    }
}
