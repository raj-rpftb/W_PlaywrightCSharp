using Microsoft.Playwright;

namespace PracticeAutomationTests.Pages
{
    public class LoginPage : BasePage
    {
        // Locators
        private const string UsernameInputSelector = "input[name='username']";
        private const string PasswordInputSelector = "input[name='password']";
        private const string LoginButtonSelector = "button[type='submit']";
        private const string PageHeadingSelector = "h2";
        private const string FlashMessageSelector = "#flash";
        private const string LogoutButtonSelector = "a.button.secondary.radius";

        // Page URL
        private readonly string _pageUrl;

        public LoginPage(IPage page) : base(page)
        {
            _pageUrl = $"{BaseUrl}/login";
        }

        /// <summary>
        /// Navigate to the login page
        /// </summary>
        public async Task NavigateAsync()
        {
            await NavigateToAsync(_pageUrl);
        }

        /// <summary>
        /// Get the page heading text
        /// </summary>
        public async Task<string?> GetPageHeadingAsync()
        {
            return await GetTextContentAsync(PageHeadingSelector);
        }

        /// <summary>
        /// Enter username
        /// </summary>
        public async Task EnterUsernameAsync(string username)
        {
            await FillAsync(UsernameInputSelector, username);
        }

        /// <summary>
        /// Enter password
        /// </summary>
        public async Task EnterPasswordAsync(string password)
        {
            await FillAsync(PasswordInputSelector, password);
        }

        /// <summary>
        /// Click login button
        /// </summary>
        public async Task ClickLoginButtonAsync()
        {
            await ClickAsync(LoginButtonSelector);
        }

        /// <summary>
        /// Perform login with credentials
        /// </summary>
        public async Task LoginAsync(string username, string password)
        {
            await EnterUsernameAsync(username);
            await EnterPasswordAsync(password);
            await ClickLoginButtonAsync();
        }

        /// <summary>
        /// Check if on login page
        /// </summary>
        public bool IsOnLoginPage()
        {
            return GetCurrentUrl() == _pageUrl;
        }

        /// <summary>
        /// Wait for redirect to secure area
        /// </summary>
        public async Task WaitForSecureAreaAsync()
        {
            await WaitForUrlAsync("**/secure");
        }

        /// <summary>
        /// Check if on secure page
        /// </summary>
        public bool IsOnSecurePage()
        {
            return GetCurrentUrl().Contains("/secure");
        }

        /// <summary>
        /// Get flash message text
        /// </summary>
        public async Task<string?> GetFlashMessageAsync()
        {
            return await GetTextContentAsync(FlashMessageSelector);
        }

        /// <summary>
        /// Check if logout button is visible
        /// </summary>
        public async Task<bool> IsLogoutButtonVisibleAsync()
        {
            return await IsElementVisibleAsync(LogoutButtonSelector);
        }
    }
}
