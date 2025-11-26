using NUnit.Framework;
using PracticeAutomationTests.Configuration;

[assembly: Parallelizable(ParallelScope.Fixtures)]
[assembly: LevelOfParallelism(3)]

namespace PracticeAutomationTests
{
    /// <summary>
    /// Assembly-level configuration for parallel test execution
    /// This class configures NUnit to run tests in parallel
    /// </summary>
    [SetUpFixture]
    public class AssemblySetup
    {
        private static ParallelConfiguration? _parallelConfig;

        [OneTimeSetUp]
        public void GlobalSetup()
        {
            _parallelConfig = ParallelConfiguration.Load();
            
            Console.WriteLine("=== Test Assembly Initialization ===");
            Console.WriteLine($"Parallel Execution: {(_parallelConfig.IsParallelExecutionEnabled() ? "ENABLED" : "DISABLED")}");
            Console.WriteLine($"Max Degree of Parallelism: {_parallelConfig.GetMaxDegreeOfParallelism()}");
            Console.WriteLine($"Parallel Scope: {_parallelConfig.ParallelExecution.ParallelScope}");
            Console.WriteLine("====================================");
        }

        [OneTimeTearDown]
        public void GlobalTeardown()
        {
            Console.WriteLine("=== Test Assembly Cleanup Complete ===");
        }
    }
}
