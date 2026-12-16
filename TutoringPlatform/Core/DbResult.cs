using System.Collections.Generic;

public class DbResult
{
    public bool Success { get; set; }
    public bool Ok => Success;
    public int Code { get; set; }
    public int ErrorNumber { get; set; }
    public string Message { get; set; }
    public Dictionary<string, object> Outputs { get; } = new Dictionary<string, object>();
}
