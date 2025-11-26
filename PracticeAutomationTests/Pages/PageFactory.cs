using Microsoft.Playwright;

namespace PracticeAutomationTests.Pages
{
    /// <summary>
    /// Factory class to create page objects
    /// </summary>
    public class PageFactory
    {
        private readonly IPage _page;

        public PageFactory(IPage page)
        {
            _page = page;
        }

        /// <summary>
        /// Create HomePage instance
        /// </summary>
        public HomePage CreateHomePage()
        {
            return new HomePage(_page);
        }

        /// <summary>
        /// Create LoginPage instance
        /// </summary>
        public LoginPage CreateLoginPage()
        {
            return new LoginPage(_page);
        }

        /// <summary>
        /// Get the current page instance for direct access if needed
        /// </summary>
        public IPage GetPage()
        {
            return _page;
        }
    }
}
