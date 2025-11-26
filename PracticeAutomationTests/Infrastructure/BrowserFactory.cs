using Microsoft.Playwright;
using PracticeAutomationTests.Configuration;

namespace PracticeAutomationTests.Infrastructure
{
    public class BrowserFactory
    {
        private static TestConfiguration? _config;
        
        public static TestConfiguration Configuration
        {
            get
            {
                _config ??= TestConfiguration.Load();
                return _config;
            }
        }

        public static async Task<IBrowser> CreateBrowserAsync(
            IPlaywright playwright, 
            string? browserName = null)
        {
            browserName ??= Configuration.DefaultBrowser;
            
            var browserConfig = Configuration.GetBrowserConfig(browserName) 
                ?? new BrowserConfig { Name = browserName };

            var launchOptions = new BrowserTypeLaunchOptions
            {
                Headless = browserConfig.Headless,
                SlowMo = browserConfig.SlowMo
            };

            return browserName.ToLower() switch
            {
                "chromium" => await playwright.Chromium.LaunchAsync(launchOptions),
                "firefox" => await playwright.Firefox.LaunchAsync(launchOptions),
                "webkit" => await playwright.Webkit.LaunchAsync(launchOptions),
                _ => await playwright.Chromium.LaunchAsync(launchOptions)
            };
        }

        public static List<string> GetEnabledBrowserNames()
        {
            return Configuration.GetEnabledBrowsers()
                .Select(b => b.Name)
                .ToList();
        }

        public static async Task<Dictionary<string, IBrowser>> CreateAllEnabledBrowsersAsync(
            IPlaywright playwright)
        {
            var browsers = new Dictionary<string, IBrowser>();
            
            foreach (var browserName in GetEnabledBrowserNames())
            {
                try
                {
                    var browser = await CreateBrowserAsync(playwright, browserName);
                    browsers[browserName] = browser;
                }
                catch (Exception ex)
                {
                    Console.WriteLine($"Failed to launch {browserName}: {ex.Message}");
                }
            }

            return browsers;
        }
    }
}
