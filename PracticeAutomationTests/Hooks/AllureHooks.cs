using Allure.Net.Commons;
using Reqnroll;

namespace PracticeAutomationTests.Hooks
{
    [Binding]
    public class AllureHooks
    {
        [BeforeTestRun]
        public static void BeforeTestRun()
        {
            // Set up Allure configuration
            var configPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "allureConfig.json");
            if (File.Exists(configPath))
            {
                Environment.SetEnvironmentVariable("ALLURE_CONFIG", configPath);
            }
        }

        [AfterStep]
        public void AfterStep(ScenarioContext scenarioContext)
        {
            if (scenarioContext.TestError != null)
            {
                AllureApi.AddAttachment(
                    "Error Details",
                    "text/plain",
                    System.Text.Encoding.UTF8.GetBytes(
                        $"Message: {scenarioContext.TestError.Message}\n\nStack Trace:\n{scenarioContext.TestError.StackTrace}"
                    )
                );
            }
        }
    }
}
