using System.Collections.Concurrent;
using System.Diagnostics;
using PracticeAutomationTests.Configuration;

namespace PracticeAutomationTests.Infrastructure
{
    /// <summary>
    /// Utility class for parallel test execution across multiple browsers
    /// </summary>
    public class ParallelTestExecutor
    {
        private readonly ParallelConfiguration _parallelConfig;
        private readonly TestConfiguration _browserConfig;
        private readonly ConcurrentBag<TestResult> _results;

        public ParallelTestExecutor()
        {
            _parallelConfig = ParallelConfiguration.Load();
            _browserConfig = TestConfiguration.Load();
            _results = new ConcurrentBag<TestResult>();
        }

        /// <summary>
        /// Execute tests in parallel across multiple browsers
        /// </summary>
        public async Task<List<TestResult>> ExecuteTestsInParallelAsync(
            Func<string, Task<TestResult>> testAction)
        {
            var browsers = _browserConfig.GetEnabledBrowsers();
            var stopwatch = Stopwatch.StartNew();

            Console.WriteLine($"Starting parallel execution with {browsers.Count} browsers...");

            if (_parallelConfig.IsParallelExecutionEnabled())
            {
                var parallelOptions = new ParallelOptions
                {
                    MaxDegreeOfParallelism = _parallelConfig.GetMaxDegreeOfParallelism()
                };

                await Parallel.ForEachAsync(browsers, parallelOptions, async (browser, cancellationToken) =>
                {
                    Console.WriteLine($"[{Thread.CurrentThread.ManagedThreadId}] Starting tests on {browser.Name}");
                    var result = await testAction(browser.Name);
                    _results.Add(result);
                    Console.WriteLine($"[{Thread.CurrentThread.ManagedThreadId}] Completed tests on {browser.Name}");
                });
            }
            else
            {
                // Sequential execution
                foreach (var browser in browsers)
                {
                    Console.WriteLine($"Starting tests on {browser.Name}");
                    var result = await testAction(browser.Name);
                    _results.Add(result);
                    Console.WriteLine($"Completed tests on {browser.Name}");
                }
            }

            stopwatch.Stop();
            Console.WriteLine($"Total execution time: {stopwatch.Elapsed.TotalSeconds:F2} seconds");

            return _results.ToList();
        }

        /// <summary>
        /// Execute a single test scenario across multiple browsers in parallel
        /// </summary>
        public async Task<Dictionary<string, TestResult>> ExecuteScenarioAcrossBrowsersAsync(
            Func<string, Task<bool>> scenarioAction)
        {
            var browsers = _browserConfig.GetEnabledBrowsers();
            var results = new ConcurrentDictionary<string, TestResult>();

            var parallelOptions = new ParallelOptions
            {
                MaxDegreeOfParallelism = _parallelConfig.IsParallelExecutionEnabled() 
                    ? _parallelConfig.GetMaxDegreeOfParallelism() 
                    : 1
            };

            await Parallel.ForEachAsync(browsers, parallelOptions, async (browser, cancellationToken) =>
            {
                var stopwatch = Stopwatch.StartNew();
                try
                {
                    var passed = await scenarioAction(browser.Name);
                    stopwatch.Stop();

                    results[browser.Name] = new TestResult
                    {
                        BrowserName = browser.Name,
                        Passed = passed,
                        Duration = stopwatch.Elapsed
                    };
                }
                catch (Exception ex)
                {
                    stopwatch.Stop();
                    results[browser.Name] = new TestResult
                    {
                        BrowserName = browser.Name,
                        Passed = false,
                        Duration = stopwatch.Elapsed,
                        ErrorMessage = ex.Message
                    };
                }
            });

            return results.ToDictionary(kvp => kvp.Key, kvp => kvp.Value);
        }
    }

    /// <summary>
    /// Result of a test execution
    /// </summary>
    public class TestResult
    {
        public string BrowserName { get; set; } = string.Empty;
        public bool Passed { get; set; }
        public TimeSpan Duration { get; set; }
        public string? ErrorMessage { get; set; }
        public int TestCount { get; set; }
        public int PassedCount { get; set; }
        public int FailedCount { get; set; }
    }
}
