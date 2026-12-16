using System;
using System.Data;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Web;
using System.Web.Hosting;

public static class ProfilePicture
{
    public const int MaxBytes = 3 * 1024 * 1024;
    const int Size = 256;

    static string Folder
    {
        get
        {
            string dir = HostingEnvironment.MapPath("~/App_Data/avatars/");
            Directory.CreateDirectory(dir);
            return dir;
        }
    }

    public static string PathOf(string fileName)
    {
        if (string.IsNullOrEmpty(fileName) || fileName != Path.GetFileName(fileName)) return null;
        return Path.Combine(Folder, fileName);
    }

    public static string FileOf(object userId)
    {
        return Db.Scalar("SELECT FileName FROM dbo.h_ProfilePicture WHERE UserID = @id", "@id", userId) as string;
    }

    // The file name changes with every upload, so browsers never show an old picture.
    public static string UrlOf(object userId)
    {
        string file = FileOf(userId);
        return file == null ? null : VirtualPathUtility.ToAbsolute("~/Shared/Avatar.ashx") + "?id=" + userId + "&v=" + Path.GetFileNameWithoutExtension(file);
    }

    // The upload is decoded and redrawn as a fresh 256x256 PNG, so only real pictures are kept
    // and nothing else hidden in the uploaded file is ever stored or served.
    public static string Save(HttpPostedFile upload, int userId)
    {
        if (upload == null || upload.ContentLength == 0) return "Choose a picture first.";
        if (upload.ContentLength > MaxBytes) return "That picture is bigger than 3 MB. Choose a smaller one.";

        Image source;
        try { source = Image.FromStream(upload.InputStream, true, true); }
        catch (ArgumentException) { return "That file isn't a picture we can read. Use a JPG, PNG or GIF."; }

        string fileName = userId + "-" + Guid.NewGuid().ToString("N").Substring(0, 12) + ".png";
        using (source)
        using (var square = new Bitmap(Size, Size))
        {
            int side = Math.Min(source.Width, source.Height);
            var crop = new Rectangle((source.Width - side) / 2, (source.Height - side) / 2, side, side);
            using (Graphics g = Graphics.FromImage(square))
            {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.SmoothingMode = SmoothingMode.HighQuality;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.DrawImage(source, new Rectangle(0, 0, Size, Size), crop, GraphicsUnit.Pixel);
            }
            square.Save(PathOf(fileName), ImageFormat.Png);
        }

        DbResult r = Db.Exec("dbo.h_SetProfilePicture", "@user_id", userId, "@file_name", fileName,
            Db.Out("@old_file", SqlDbType.VarChar).WithSize(100));
        if (!r.Success)
        {
            TryDelete(fileName);
            return r.Message;
        }
        TryDelete(r.Outputs["@old_file"] as string);
        return null;
    }

    public static bool Remove(int userId)
    {
        DbResult r = Db.Exec("dbo.h_RemoveProfilePicture", "@user_id", userId,
            Db.Out("@old_file", SqlDbType.VarChar).WithSize(100));
        if (r.Success) TryDelete(r.Outputs["@old_file"] as string);
        return r.Success;
    }

    public static void TryDelete(string fileName)
    {
        string path = PathOf(fileName);
        try { if (path != null && File.Exists(path)) File.Delete(path); }
        catch (IOException) { }
    }

    static System.Data.SqlClient.SqlParameter WithSize(this System.Data.SqlClient.SqlParameter p, int size)
    {
        p.Size = size;
        return p;
    }
}
