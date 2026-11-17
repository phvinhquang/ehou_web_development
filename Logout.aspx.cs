using System;
using System.Web.UI;
using WebApp.Helpers;

namespace WebApp
{
    public partial class Logout : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthGuard.SignOut();
            Response.Redirect("~/Login.aspx");
        }
    }
}
