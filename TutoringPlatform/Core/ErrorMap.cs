using System;
using System.Collections.Generic;
using System.Data.SqlClient;

public static class ReturnCode
{
    public const int Success = 0, InvalidInput = -1, Duplicate = -2, NotAllowed = -3, WrongStatus = -4,
        TimeConflict = -5, LimitExceeded = -6, PaymentCannotBeMade = -7, NoEligibleTutor = -8, NothingToProcess = -9;
}

public static partial class ErrorMap
{
    public const int Ok = ReturnCode.Success, Invalid = ReturnCode.InvalidInput, Duplicate = ReturnCode.Duplicate,
        NotAllowed = ReturnCode.NotAllowed, WrongStatus = ReturnCode.WrongStatus, Conflict = ReturnCode.TimeConflict,
        Limit = ReturnCode.LimitExceeded, Payment = ReturnCode.PaymentCannotBeMade, NoTutor = ReturnCode.NoEligibleTutor,
        Nothing = ReturnCode.NothingToProcess;

    static readonly Dictionary<int, Tuple<int, string>> Map = new Dictionary<int, Tuple<int, string>>();

    static void Add(int throwNumber, int code, string message) => Map[throwNumber] = Tuple.Create(code, message);

    static ErrorMap()
    {
        AddAccountErrors(); AddVerificationErrors(); AddDisputeErrors(); AddTutorSchedulingErrors(); AddStudentLearningErrors();
    }

    public static DbResult FromSqlError(SqlException ex)
    {
        if (Map.TryGetValue(ex.Number, out var e))
            return new DbResult { Success = false, Code = e.Item1, ErrorNumber = ex.Number, Message = e.Item2 };

        System.Diagnostics.Trace.TraceError(ex.ToString());
        return new DbResult { Success = false, Code = ReturnCode.InvalidInput, ErrorNumber = ex.Number,
            Message = "Something went wrong and nothing was saved. Try again, and contact support if it keeps happening." };
    }
}

// Picks the text for a result: the page's own wording for that code wins.
public static class Messages
{
    public static string For(DbResult r, IDictionary<int, string> wording = null)
    {
        if (r.Success) return "Done.";
        if (wording != null && wording.TryGetValue(r.Code, out string text)) return text;
        return r.Message;
    }
}
