using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

public static class Db
{
    static string Cs => ConfigurationManager.ConnectionStrings["Tutoring"].ConnectionString;

    public static SqlParameter P(string name, object value) => new SqlParameter(name, value ?? DBNull.Value);

    public static SqlParameter Out(string name, SqlDbType type) =>
        new SqlParameter(name, type) { Direction = ParameterDirection.Output };

    static void AddParameters(SqlCommand cmd, object[] args)
    {
        if (args == null) return;
        for (int i = 0; i < args.Length; i++)
        {
            if (args[i] is SqlParameter p) { cmd.Parameters.Add(p); continue; }
            string name = (string)args[i];
            object value = i + 1 < args.Length ? args[++i] : null;
            cmd.Parameters.Add(new SqlParameter(name, value ?? DBNull.Value));
        }
    }

    // Runs a stored procedure. Never throws: a THROW comes back as a failed DbResult.
    public static DbResult Exec(string proc, params object[] args)
    {
        using (var con = new SqlConnection(Cs))
        using (var cmd = new SqlCommand(proc, con) { CommandType = CommandType.StoredProcedure })
        {
            AddParameters(cmd, args);
            try
            {
                con.Open();
                cmd.ExecuteNonQuery();
                var r = new DbResult { Success = true, Code = ReturnCode.Success };
                foreach (SqlParameter p in cmd.Parameters)
                    if (p.Direction != ParameterDirection.Input)
                        r.Outputs[p.ParameterName] = p.Value;
                return r;
            }
            catch (SqlException ex)
            {
                return ErrorMap.FromSqlError(ex);
            }
        }
    }

    public static DbResult ExecProc(string proc, params object[] args) => Exec(proc, args);

    public static DataTable Query(string sql, params object[] args)
    {
        using (var con = new SqlConnection(Cs))
        using (var cmd = new SqlCommand(sql, con))
        using (var da = new SqlDataAdapter(cmd))
        {
            AddParameters(cmd, args);
            var t = new DataTable();
            da.Fill(t);
            return t;
        }
    }

    public static DataRow QueryRow(string sql, params object[] args)
    {
        DataTable t = Query(sql, args);
        return t.Rows.Count == 0 ? null : t.Rows[0];
    }

    public static object Scalar(string sql, params object[] args)
    {
        using (var con = new SqlConnection(Cs))
        using (var cmd = new SqlCommand(sql, con))
        {
            AddParameters(cmd, args);
            con.Open();
            object v = cmd.ExecuteScalar();
            return v == DBNull.Value ? null : v;
        }
    }

    public static object QueryValue(string sql, params object[] args) => Scalar(sql, args);
}
