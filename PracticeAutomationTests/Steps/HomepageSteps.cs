using Reqnroll;
using NUnit.Framework;
using System.Threading.Tasks;
using Allure.NUnit.Attributes;
using PracticeAutomationTests.Pages;

namespace PracticeAutomationTests.Steps
{
    [Binding]
    [AllureSuite("Homepage Tests")]
    [AllureFeature("Homepage Access")]
    public class HomepageSteps
    {
        private PageFactory? _pageFactory;
        private HomePage? _homePage;
        private readonly ScenarioContext _scenarioContext;

        public HomepageSteps(ScenarioContext scenarioContext)
        {
            _scenarioContext = scenarioContext;
        }

        private PageFactory GetPageFactory()
        {
            if (_scenarioContext.ContainsKey("pageFactory"))
            {
                _pageFactory = _scenarioContext["pageFactory"] as PageFactory;
            }
            return _pageFactory!;
        }

        [When("I navigate to the homepage")]
        [AllureStep("Navigate to homepage")]
        public async Task WhenINavigateToTheHomepage()
        {
            _homePage = GetPageFactory().CreateHomePage();
            await _homePage.NavigateAsync();
        }

        [Then(@"I should see the heading ""(.*)""")]
        [AllureStep("Verify heading text: {0}")]
        public async Task ThenIShouldSeeTheHeading(string expectedHeading)
        {
            if (_homePage == null)
            {
                _homePage = GetPageFactory().CreateHomePage();
            }
            
            var actualHeading = await _homePage.GetHeadingTextAsync();
            
            Assert.That(actualHeading, Does.Contain(expectedHeading), 
                $"Expected heading to contain '{expectedHeading}', but found '{actualHeading}'");
        }
    }
}
