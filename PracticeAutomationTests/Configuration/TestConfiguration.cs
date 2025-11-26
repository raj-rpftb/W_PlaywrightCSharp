using System.Text.Json;

namespace PracticeAutomationTests.Configuration
{
    public class BrowserConfig
    {
        public string Name { get; set; } = "chromium";
        public bool Enabled { get; set; } = true;
        public bool Headless { get; set; } = false;
        public int SlowMo { get; set; } = 0;
    }

    public class TestConfiguration
    {
        public List<BrowserConfig> Browsers { get; set; } = new();
        public string DefaultBrowser { get; set; } = "chromium";
        public bool ParallelExecution { get; set; } = false;
        public bool ScreenshotOnFailure { get; set; } = true;
        public bool VideoOnFailure { get; set; } = false;
        public bool TraceOnFailure { get; set; } = false;

        public static TestConfiguration Load(string configPath = "browserConfig.json")
        {
            try
            {
                var fullPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, configPath);
                if (File.Exists(fullPath))
                {
                    var json = File.ReadAllText(fullPath);
                    return JsonSerializer.Deserialize<TestConfiguration>(json, new JsonSerializerOptions
                    {
                        PropertyNameCaseInsensitive = true
                    }) ?? new TestConfiguration();
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Failed to load browser config: {ex.Message}");
            }

            return new TestConfiguration();
        }

        public List<BrowserConfig> GetEnabledBrowsers()
        {
            return Browsers.Where(b => b.Enabled).ToList();
        }

        public BrowserConfig? GetBrowserConfig(string browserName)
        {
            return Browsers.FirstOrDefault(b => 
                b.Name.Equals(browserName, StringComparison.OrdinalIgnoreCase));
        }
    }
}
