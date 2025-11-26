using Reqnroll;
using Microsoft.Playwright;
using Allure.Net.Commons;
using PracticeAutomationTests.Infrastructure;
using PracticeAutomationTests.Pages;

namespace PracticeAutomationTests.Steps
{
    [Binding]
    public class CommonSteps
    {
        private IBrowser? _browser;
        private IPage? _page;
        private string? _currentBrowser;
        private PageFactory? _pageFactory;

        // Shared context to pass browser and page between step classes
        private readonly ScenarioContext _scenarioContext;

        public CommonSteps(ScenarioContext scenarioContext)
        {
            _scenarioContext = scenarioContext;
        }

        [BeforeScenario]
        public async Task BeforeScenario()
        {
            var playwright = await Playwright.CreateAsync();
            
            // Get browser from environment variable or use default
            _currentBrowser = Environment.GetEnvironmentVariable("BROWSER") 
                ?? BrowserFactory.Configuration.DefaultBrowser;
            
            _browser = await BrowserFactory.CreateBrowserAsync(playwright, _currentBrowser);
            
            // Store in scenario context for other step classes
            _scenarioContext["browser"] = _browser;
            _scenarioContext["currentBrowser"] = _currentBrowser;
            
            Console.WriteLine($"Test running on: {_currentBrowser}");
        }

        [AfterScenario]
        public async Task AfterScenario()
        {
            // Retrieve page from context if it was created
            if (_scenarioContext.ContainsKey("page"))
            {
                _page = _scenarioContext["page"] as IPage;
            }

            if (_page != null && BrowserFactory.Configuration.ScreenshotOnFailure)
            {
                try
                {
                    var screenshot = await _page.ScreenshotAsync();
                    AllureApi.AddAttachment(
                        $"Final Screenshot - {_currentBrowser}", 
                        "image/png", 
                        screenshot, 
                        ".png"
                    );
                }
                catch
                {
                    // Screenshot failed, continue cleanup
                }
            }
            
            if (_browser != null)
                await _browser.CloseAsync();
        }

        [Given("I launch the browser")]
        public async Task GivenILaunchTheBrowser()
        {
            if (_scenarioContext.ContainsKey("browser"))
            {
                _browser = _scenarioContext["browser"] as IBrowser;
            }

            _page = await _browser!.NewPageAsync();
            _scenarioContext["page"] = _page;
            
            // Create and store PageFactory
            _pageFactory = new PageFactory(_page);
            _scenarioContext["pageFactory"] = _pageFactory;
        }
    }
}
