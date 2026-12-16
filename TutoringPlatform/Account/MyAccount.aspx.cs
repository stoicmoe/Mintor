using System;
using System.Data;

namespace Mintor.Account
{
    public partial class MyAccount : AnySignedInPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) LoadPhones();
            ShowPhoto();
        }

        void ShowPhoto()
        {
            string url = ProfilePicture.UrlOf(CurrentUser.Id);
            imgPhoto.Visible = url != null;
            imgPhoto.ImageUrl = url ?? "";
            litPhotoInitials.Visible = url == null;
            string initials = "";
            foreach (string part in (CurrentUser.Name ?? "").Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries))
                if (initials.Length < 2) initials += char.ToUpperInvariant(part[0]);
            litPhotoInitials.Text = initials;
            btnRemovePhoto.Visible = url != null;
            btnPhoto.Text = url == null ? "Upload picture" : "Change picture";
        }

        protected void btnPhoto_Click(object sender, EventArgs e)
        {
            string error = ProfilePicture.Save(filPhoto.PostedFile, (int)CurrentUser.Id);
            if (error != null) { Master.ShowError(error); return; }
            Session["Flash"] = "Your new profile picture is saved.";
            Session["FlashOk"] = true;
            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        protected void btnRemovePhoto_Click(object sender, EventArgs e)
        {
            bool ok = ProfilePicture.Remove((int)CurrentUser.Id);
            Session["Flash"] = ok ? "Your profile picture was removed." : "You have no profile picture to remove.";
            Session["FlashOk"] = ok;
            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        protected void btnPassword_Click(object sender, EventArgs e)
        {
            Page.Validate("pw");
            if (!Page.IsValid) return;

            // Change_Password never THROWs: it sets @success = 0 for every failure.
            // The validators above already ruled out "repeat doesn't match" and
            // "new equals old", so the only failure left is a wrong current password.
            DbResult r = Db.Exec("Change_Password",
                Db.P("@user_id", CurrentUser.Id),
                Db.P("@old_password", txtOld.Text),
                Db.P("@new_password", txtNew.Text),
                Db.P("@new_password_repeat", txtNew2.Text),
                Db.Out("@success", SqlDbType.Bit));

            if (r.Success && Convert.ToBoolean(r.Outputs["@success"]))
                Master.ShowResult(r, "Your password was changed. Use the new one next time you log in.");
            else if (r.Success)
                Master.ShowError("Your current password is wrong, so nothing was changed. Type it again.");
            else
                Master.ShowResult(r, null);
        }

        protected void btnPhone_Click(object sender, EventArgs e)
        {
            Page.Validate("ph");
            if (!Page.IsValid) return;

            string phone = txtPhone.Text.Trim();
            DbResult r = Db.Exec("Add_Phone_Number", Db.P("@user_id", CurrentUser.Id), Db.P("@phone", phone));
            Master.ShowResult(r, phone + " was added to your account.");
            if (r.Success) txtPhone.Text = "";
            LoadPhones();
        }

        void LoadPhones()
        {
            DataTable t = Db.Query("SELECT * FROM dbo.h_MyPhones(@id) ORDER BY phone_number", Db.P("@id", CurrentUser.Id));
            rptPhones.DataSource = t;
            rptPhones.DataBind();
            rptPhones.Visible = t.Rows.Count > 0;
            lblNoPhones.Visible = t.Rows.Count == 0;
        }
    }
}
