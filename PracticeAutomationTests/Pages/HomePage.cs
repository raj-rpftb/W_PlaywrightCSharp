using Microsoft.Playwright;

namespace PracticeAutomationTests.Pages
{
    public class HomePage : BasePage
    {
        // Locators
        private const string HeadingSelector = "h1";
        private const string SubheadingSelector = "p.lead";
        private const string NavigationMenuSelector = "nav";

        // Page URL
        private readonly string _pageUrl;

        public HomePage(IPage page) : base(page)
        {
            _pageUrl = BaseUrl;
        }

        /// <summary>
        /// Navigate to the homepage
        /// </summary>
        public async Task NavigateAsync()
        {
            await NavigateToAsync(_pageUrl);
            await WaitForPageLoadAsync();
        }

        /// <summary>
        /// Get the main heading text
        /// </summary>
        public async Task<string?> GetHeadingTextAsync()
        {
            await WaitForElementAsync(HeadingSelector);
            return await GetTextContentAsync(HeadingSelector);
        }

        /// <summary>
        /// Get the subheading text
        /// </summary>
        public async Task<string?> GetSubheadingTextAsync()
        {
            return await GetTextContentAsync(SubheadingSelector);
        }

        /// <summary>
        /// Check if navigation menu is visible
        /// </summary>
        public async Task<bool> IsNavigationMenuVisibleAsync()
        {
            return await IsElementVisibleAsync(NavigationMenuSelector);
        }

        /// <summary>
        /// Verify homepage is loaded
        /// </summary>
        public bool IsOnHomePage()
        {
            return GetCurrentUrl() == _pageUrl || GetCurrentUrl() == $"{_pageUrl}/";
        }
    }
}
