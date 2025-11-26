using Reqnroll;
using NUnit.Framework;
using System.Threading.Tasks;
using Allure.Net.Commons;
using Allure.NUnit.Attributes;
using PracticeAutomationTests.Pages;

namespace PracticeAutomationTests.Steps
{
    [Binding]
    [AllureSuite("Login Tests")]
    [AllureFeature("User Authentication")]
    public class LoginSteps
    {
        private PageFactory? _pageFactory;
        private LoginPage? _loginPage;
        private readonly ScenarioContext _scenarioContext;

        public LoginSteps(ScenarioContext scenarioContext)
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

        [Given("I navigate to the login page")]
        [AllureStep("Navigate to login page")]
        public async Task GivenINavigateToTheLoginPage()
        {
            _loginPage = GetPageFactory().CreateLoginPage();
            await _loginPage.NavigateAsync();
        }

        [Then("the login page should be displayed")]
        [AllureStep("Verify login page is displayed")]
        public async Task ThenTheLoginPageShouldBeDisplayed()
        {
            if (_loginPage == null)
            {
                _loginPage = GetPageFactory().CreateLoginPage();
            }

            Assert.That(_loginPage.IsOnLoginPage(), Is.True, "Should be on login page");
            
            var loginHeader = await _loginPage.GetPageHeadingAsync();
            Assert.That(loginHeader, Does.Contain("test the login page"));
        }

        [When(@"I enter username ""(.*)"" and password ""(.*)""")]
        [AllureStep("Enter username: {0} and password")]
        public async Task WhenIEnterUsernameAndPassword(string username, string password)
        {
            if (_loginPage == null)
            {
                _loginPage = GetPageFactory().CreateLoginPage();
            }

            await _loginPage.LoginAsync(username, password);
        }

        [When("I click the login button")]
        [AllureStep("Click login button")]
        public async Task WhenIClickTheLoginButton()
        {
            if (_loginPage == null)
            {
                _loginPage = GetPageFactory().CreateLoginPage();
            }

            await _loginPage.ClickLoginButtonAsync();
        }

        [Then("I should be redirected to the secure page")]
        [AllureStep("Verify redirection to secure page")]
        public async Task ThenIShouldBeRedirectedToTheSecurePage()
        {
            if (_loginPage == null)
            {
                _loginPage = GetPageFactory().CreateLoginPage();
            }

            await _loginPage.WaitForSecureAreaAsync();
            Assert.That(_loginPage.IsOnSecurePage(), Is.True, "Should be redirected to secure page");
        }

        [Then(@"I should see the success message ""(.*)""")]
        [AllureStep("Verify success message: {0}")]
        public async Task ThenIShouldSeeTheSuccessMessage(string message)
        {
            if (_loginPage == null)
            {
                _loginPage = GetPageFactory().CreateLoginPage();
            }

            var successMessage = await _loginPage.GetFlashMessageAsync();
            Assert.That(successMessage, Does.Contain(message));
        }

        [Then("the Logout button should be visible")]
        [AllureStep("Verify Logout button is visible")]
        public async Task ThenTheLogoutButtonShouldBeVisible()
        {
            if (_loginPage == null)
            {
                _loginPage = GetPageFactory().CreateLoginPage();
            }

            var logoutButtonVisible = await _loginPage.IsLogoutButtonVisibleAsync();
            Assert.That(logoutButtonVisible, Is.True, "Logout button should be visible");
        }
    }
}
