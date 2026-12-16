using System;
using System.IO;
using System.Linq;

namespace Mintor.Shared
{
    public partial class DocumentUpload : System.Web.UI.UserControl
    {
        private const int MaxBytes = 5 * 1024 * 1024;
        private static readonly string[] Extensions = { ".pdf", ".png", ".jpg", ".jpeg" };

        public bool HasFile { get { return filFile.HasFile; } }

        public string Check()
        {
            if (!filFile.HasFile)
                return filFile.PostedFile != null && filFile.FileName.Length > 0
                    ? "This file is empty. Choose another file." : "Choose a file to upload.";
            if (!Extensions.Contains(Path.GetExtension(filFile.FileName).ToLowerInvariant()))
                return "Only PDF, PNG and JPG files can be uploaded. Choose a file of one of these types.";
            if (filFile.PostedFile.ContentLength > MaxBytes)
                return "This file is " + Fmt.FileSize(filFile.PostedFile.ContentLength) + ". Choose a file of at most 5 MB.";
            if (Path.GetFileName(filFile.FileName).Length > 100)
                return "The file name is longer than 100 characters. Rename the file and try again.";
            if (txtDescription.Text.Trim().Length > 255)
                return "The description is longer than 255 characters. Shorten it.";
            return null;
        }

        public DbResult Save(int userId, string documentType, int? disputeId)
        {
            string name = Path.GetFileName(filFile.FileName);
            string location = userId + "/" + Guid.NewGuid().ToString("N") + Path.GetExtension(name).ToLowerInvariant();
            string path = PathOf(location);
            Directory.CreateDirectory(Path.GetDirectoryName(path));
            filFile.SaveAs(path);

            string description = txtDescription.Text.Trim();
            DbResult result = Db.ExecProc("Upload_Document",
                "@user_id", userId, "@document_type", documentType,
                "@description", description.Length == 0 ? null : description,
                "@file_name", name, "@storage_location", location,
                "@file_size", filFile.PostedFile.ContentLength, "@dispute_id", disputeId);

            if (!result.Ok) File.Delete(path);
            return result;
        }

        public static string PathOf(string storageLocation)
        {
            string root = Path.GetFullPath(System.Web.Hosting.HostingEnvironment.MapPath("~/App_Data/uploads/"));
            string path = Path.GetFullPath(Path.Combine(root, storageLocation.TrimStart('/', '\\')));
            return path.StartsWith(root, StringComparison.OrdinalIgnoreCase) ? path : null;
        }
    }
}
