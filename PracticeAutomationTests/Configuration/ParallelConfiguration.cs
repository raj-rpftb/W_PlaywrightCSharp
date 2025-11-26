using System.Text.Json;

namespace PracticeAutomationTests.Configuration
{
    public class ParallelExecutionConfig
    {
        public bool Enabled { get; set; } = true;
        public int MaxDegreeOfParallelism { get; set; } = 3;
        public string ParallelScope { get; set; } = "Fixtures";
        public int WorkerCount { get; set; } = 0;
    }

    public class AssemblyParallelConfig
    {
        public bool Parallelizable { get; set; } = true;
        public int LevelOfParallelism { get; set; } = 3;
    }

    public class FixtureParallelConfig
    {
        public bool Parallelizable { get; set; } = true;
    }

    public class TestParallelConfig
    {
        public bool Parallelizable { get; set; } = false;
    }

    public class ParallelConfiguration
    {
        public ParallelExecutionConfig ParallelExecution { get; set; } = new();
        public AssemblyParallelConfig Assembly { get; set; } = new();
        public FixtureParallelConfig Fixture { get; set; } = new();
        public TestParallelConfig Test { get; set; } = new();

        public static ParallelConfiguration Load(string configPath = "parallelConfig.json")
        {
            try
            {
                var fullPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, configPath);
                if (File.Exists(fullPath))
                {
                    var json = File.ReadAllText(fullPath);
                    return JsonSerializer.Deserialize<ParallelConfiguration>(json, new JsonSerializerOptions
                    {
                        PropertyNameCaseInsensitive = true
                    }) ?? new ParallelConfiguration();
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Failed to load parallel config: {ex.Message}");
            }

            return new ParallelConfiguration();
        }

        public bool IsParallelExecutionEnabled()
        {
            return ParallelExecution.Enabled;
        }

        public int GetMaxDegreeOfParallelism()
        {
            return ParallelExecution.MaxDegreeOfParallelism;
        }
    }
}
