using Microsoft.Playwright;

namespace PracticeAutomationTests.Pages
{
    public abstract class BasePage
    {
        protected readonly IPage Page;
        protected readonly string BaseUrl = "https://practice.expandtesting.com";

        protected BasePage(IPage page)
        {
            Page = page;
        }

        /// <summary>
        /// Navigate to a specific URL
        /// </summary>
        public async Task NavigateToAsync(string url)
        {
            await Page.GotoAsync(url);
        }

        /// <summary>
        /// Get the current page URL
        /// </summary>
        public string GetCurrentUrl()
        {
            return Page.Url;
        }

        /// <summary>
        /// Wait for page to load
        /// </summary>
        public async Task WaitForPageLoadAsync()
        {
            await Page.WaitForLoadStateAsync(LoadState.NetworkIdle);
        }

        /// <summary>
        /// Take a screenshot
        /// </summary>
        public async Task<byte[]> TakeScreenshotAsync()
        {
            return await Page.ScreenshotAsync();
        }

        /// <summary>
        /// Check if element is visible
        /// </summary>
        protected async Task<bool> IsElementVisibleAsync(string selector)
        {
            return await Page.IsVisibleAsync(selector);
        }

        /// <summary>
        /// Get text content of an element
        /// </summary>
        protected async Task<string?> GetTextContentAsync(string selector)
        {
            return await Page.TextContentAsync(selector);
        }

        /// <summary>
        /// Click an element
        /// </summary>
        protected async Task ClickAsync(string selector)
        {
            await Page.ClickAsync(selector);
        }

        /// <summary>
        /// Fill input field
        /// </summary>
        protected async Task FillAsync(string selector, string value)
        {
            await Page.FillAsync(selector, value);
        }

        /// <summary>
        /// Wait for element to be visible
        /// </summary>
        protected async Task WaitForElementAsync(string selector, int timeout = 30000)
        {
            await Page.WaitForSelectorAsync(selector, new PageWaitForSelectorOptions { Timeout = timeout });
        }

        /// <summary>
        /// Wait for URL pattern
        /// </summary>
        protected async Task WaitForUrlAsync(string urlPattern)
        {
            await Page.WaitForURLAsync(urlPattern);
        }
    }
}
