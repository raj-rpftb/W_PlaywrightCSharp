# ? Parallel Execution Guide

## Overview

Your Playwright .NET framework now supports **parallel test execution**, enabling tests to run concurrently across multiple browsers and test fixtures for significantly faster execution times.

---

## ? What is Parallel Execution?

Parallel execution allows multiple tests to run simultaneously instead of sequentially:

### Sequential Execution:
```
Browser 1 ? Test A (30s) ? Test B (30s) ? Total: 60s
Browser 2 ? Test A (30s) ? Test B (30s) ? Total: 60s
Browser 3 ? Test A (30s) ? Test B (30s) ? Total: 60s

Overall Time: 180 seconds
```

### Parallel Execution:
```
Browser 1 ? Test A (30s) ?
Browser 2 ? Test A (30s) ?? Running simultaneously
Browser 3 ? Test A (30s) ?

Overall Time: 30-60 seconds (3x faster!)
```

---

## ?? Files Created

| File | Purpose |
|------|---------|
| `parallelConfig.json` | Parallel execution configuration |
| `Configuration/ParallelConfiguration.cs` | Configuration loader class |
| `AssemblySetup.cs` | NUnit assembly-level parallel setup |
| `Infrastructure/ParallelTestExecutor.cs` | Parallel execution utility |
| `run-parallel-tests.ps1` | PowerShell script for parallel execution |
| `parallel.runsettings` | NUnit parallel settings file |

---

## ?? Configuration

### parallelConfig.json

```json
{
  "parallelExecution": {
    "enabled": true,                  // Enable/disable parallel execution
    "maxDegreeOfParallelism": 3,      // Max concurrent threads
    "parallelScope": "Fixtures",      // Parallel scope (Fixtures/Tests/All)
    "workerCount": 0                  // Worker threads (0 = auto)
  },
  "assembly": {
    "parallelizable": true,           // Enable at assembly level
    "levelOfParallelism": 3           // Number of parallel workers
  },
  "fixture": {
    "parallelizable": true            // Allow fixtures to run in parallel
  },
  "test": {
    "parallelizable": false           // Individual tests (keep false for stability)
  }
}
```

### Configuration Options:

| Setting | Type | Description | Recommended |
|---------|------|-------------|-------------|
| `enabled` | bool | Enable parallel execution | `true` |
| `maxDegreeOfParallelism` | int | Max concurrent threads | `3` (CPU cores - 1) |
| `parallelScope` | string | Scope level (Fixtures/Tests/All) | `"Fixtures"` |
| `levelOfParallelism` | int | NUnit worker count | `3` |

---

## ?? Running Tests in Parallel

### Method 1: Using PowerShell Script (Recommended)

```powershell
# Run tests in parallel (default)
.\run-parallel-tests.ps1

# Run on specific browsers in parallel
.\run-parallel-tests.ps1 -Browsers chromium,firefox

# Force sequential execution
.\run-parallel-tests.ps1 -Sequential

# Limit parallel threads
.\run-parallel-tests.ps1 -MaxParallel 2
```

### Method 2: Using dotnet test with RunSettings

```powershell
# Run with parallel settings
dotnet test --settings parallel.runsettings

# Run with specific parallel level
dotnet test -- NUnit.NumberOfTestWorkers=3
```

### Method 3: Direct dotnet test

```powershell
# Default (uses assembly-level settings)
dotnet test

# The framework automatically uses parallel settings from AssemblySetup.cs
```

---

## ?? Parallel Execution Modes

### 1. **Fixture-Level Parallelism** (Recommended)

Different test fixtures run in parallel, tests within a fixture run sequentially.

```
[Parallelizable(ParallelScope.Fixtures)]

Fixture 1 (Login Tests)     ?
Fixture 2 (Homepage Tests)   ?? Parallel
Fixture 3 (Search Tests)    ?

Within each fixture: Sequential
```

**Pros:**
- ? Safe for most scenarios
- ? Good balance of speed and stability
- ? No race conditions within fixtures

**Use When:** You have multiple test fixtures/features

### 2. **Test-Level Parallelism** (Advanced)

Individual tests run in parallel.

```
[Parallelizable(ParallelScope.All)]

Test 1 ?
Test 2 ?? All parallel
Test 3 ?
```

**Pros:**
- ? Maximum speed
- ?? Requires careful state management

**Use When:** Tests are completely independent

### 3. **Sequential Execution**

All tests run one after another.

```
[assembly: Parallelizable(ParallelScope.None)]

Test 1 ? Test 2 ? Test 3
```

**Use When:** 
- Debugging
- Shared resources
- Integration tests

---

## ?? Assembly-Level Configuration

### AssemblySetup.cs

```csharp
[assembly: Parallelizable(ParallelScope.Fixtures)]  // Enable parallel at fixture level
[assembly: LevelOfParallelism(3)]                   // Max 3 concurrent fixtures

[SetUpFixture]
public class AssemblySetup
{
    [OneTimeSetUp]
    public void GlobalSetup()
    {
        // Runs once before all tests
        // Load configuration
        // Initialize global resources
    }

    [OneTimeTearDown]
    public void GlobalTeardown()
    {
        // Runs once after all tests
        // Cleanup global resources
    }
}
```

---

## ?? How It Works

### Architecture:

```
parallelConfig.json
        ?
ParallelConfiguration.cs (loads config)
        ?
AssemblySetup.cs (applies at assembly level)
        ?
[Parallelizable] attributes on fixtures
        ?
NUnit Test Runner (manages parallel execution)
        ?
Multiple Browsers/Tests run concurrently
```

### Execution Flow:

```
1. Load parallelConfig.json
2. Apply [assembly: Parallelizable] attributes
3. NUnit creates worker threads (max 3)
4. Distribute fixtures across workers
   Worker 1: Login Tests (Chromium)
   Worker 2: Homepage Tests (Firefox)
   Worker 3: Login Tests (WebKit)
5. Each worker runs its tests independently
6. Collect results from all workers
7. Generate consolidated report
```

---

## ?? PowerShell Script Features

### run-parallel-tests.ps1

```powershell
# Basic usage
.\run-parallel-tests.ps1

# Advanced options
.\run-parallel-tests.ps1 `
    -Browsers chromium,firefox,webkit `
    -MaxParallel 3 `
    -GenerateReport
```

**Features:**
- ? Automatic parallel/sequential detection
- ? Progress tracking per browser
- ? Thread ID display
- ? Duration per browser
- ? Speedup calculation
- ? HTML report generation
- ? Error handling
- ? Exit codes

**Output Example:**
```
=== Parallel Test Execution ===
Testing all enabled browsers: chromium, firefox, webkit
Execution Mode: PARALLEL
Max Parallel Threads: 3

Building project...
Build complete!

[Thread 1] Testing on: chromium
[Thread 2] Testing on: firefox
[Thread 3] Testing on: webkit

? [Thread 1] chromium: 2/2 passed (32.50s)
? [Thread 2] firefox: 2/2 passed (35.20s)
? [Thread 3] webkit: 2/2 passed (38.10s)

SUMMARY
Total Duration: 38.10 seconds
Parallel Speedup: 2.78x faster
```

---

## ?? Performance Benefits

### Real-World Example:

**Scenario:** 2 tests × 3 browsers = 6 test executions

| Mode | Duration | Calculation |
|------|----------|-------------|
| **Sequential** | 180s | (30s × 2 tests) × 3 browsers |
| **Parallel (3 threads)** | 60s | max(30s × 2) across 3 browsers |
| **Speedup** | **3x faster** | 180s / 60s = 3x |

### Scaling:

| Tests | Browsers | Sequential | Parallel (3 threads) | Speedup |
|-------|----------|------------|---------------------|---------|
| 2 | 3 | 180s | 60s | 3x |
| 5 | 3 | 450s | 150s | 3x |
| 10 | 3 | 900s | 300s | 3x |

**Key Insight:** Speedup ? Number of parallel threads (up to browser count)

---

## ?? Thread Safety

### Safe Practices:

? **Each test gets its own:**
- Browser instance
- Page instance
- ScenarioContext
- Page objects

? **No shared state between parallel tests**

### Example (Safe):
```csharp
[Binding]
public class LoginSteps
{
    private readonly ScenarioContext _scenarioContext;  // ? Isolated per scenario
    private LoginPage? _loginPage;                      // ? Instance variable
    
    public LoginSteps(ScenarioContext scenarioContext)
    {
        _scenarioContext = scenarioContext;
    }
}
```

### Anti-Pattern (Unsafe):
```csharp
public class LoginSteps
{
    private static IPage _sharedPage;  // ? Shared static - race conditions!
}
```

---

## ?? Configuration Best Practices

### 1. **Choose the Right Parallel Level**

```json
// Development (fast feedback)
{
  "maxDegreeOfParallelism": 2,
  "parallelScope": "Fixtures"
}

// CI/CD (maximum speed)
{
  "maxDegreeOfParallelism": 4,
  "parallelScope": "Fixtures"
}

// Debugging (sequential)
{
  "enabled": false
}
```

### 2. **Set MaxDegreeOfParallelism**

```
Recommended: CPU Cores - 1

Examples:
- 4-core CPU ? MaxDegree = 3
- 8-core CPU ? MaxDegree = 6
- 16-core CPU ? MaxDegree = 12
```

### 3. **Use Fixture-Level for Stability**

```csharp
// Assembly level
[assembly: Parallelizable(ParallelScope.Fixtures)]  // ? Safe

// Not recommended for BDD
[assembly: Parallelizable(ParallelScope.All)]       // ?? Can be unstable
```

---

## ?? Use Cases

### Use Parallel Execution When:

? Running tests across multiple browsers  
? Have independent test fixtures  
? Need faster feedback  
? Running in CI/CD  
? Have sufficient system resources  

### Use Sequential Execution When:

? Debugging test failures  
? Shared database/resources  
? Limited system resources  
? Integration tests with dependencies  
? First-time setup/learning  

---

## ?? Troubleshooting

### Issue 1: Tests Fail in Parallel but Pass Sequentially

**Cause:** Shared state or race conditions

**Solution:**
```powershell
# Run sequential to verify
.\run-parallel-tests.ps1 -Sequential

# Check for static variables
# Ensure each test has isolated resources
```

### Issue 2: System Resource Exhaustion

**Cause:** Too many parallel threads

**Solution:**
```json
// Reduce parallelism
{
  "maxDegreeOfParallelism": 2  // Lower value
}
```

### Issue 3: Inconsistent Test Results

**Cause:** Timing issues in parallel execution

**Solution:**
```csharp
// Add explicit waits
await _page.WaitForLoadStateAsync(LoadState.NetworkIdle);
await _page.WaitForSelectorAsync("#element");
```

### Issue 4: Browser Launch Failures

**Cause:** Too many browsers launching simultaneously

**Solution:**
```json
// Stagger browser launches
{
  "maxDegreeOfParallelism": 2  // Limit concurrent browsers
}
```

---

## ?? Monitoring Parallel Execution

### Console Output:

```
=== Test Assembly Initialization ===
Parallel Execution: ENABLED
Max Degree of Parallelism: 3
Parallel Scope: Fixtures
====================================

[Thread 1] Starting tests on chromium
[Thread 2] Starting tests on firefox
[Thread 3] Starting tests on webkit

Test running on: chromium
Test running on: firefox
Test running on: webkit

[Thread 1] Completed tests on chromium
[Thread 2] Completed tests on firefox
[Thread 3] Completed tests on webkit
```

### HTML Report:

Generated at: `bin\Debug\net9.0\parallel-execution-report.html`

**Shows:**
- Execution mode (Parallel/Sequential)
- Total duration
- Per-browser results
- Parallel speedup calculation
- Success rate
- Visual indicators

---

## ?? Advanced Configuration

### Custom Parallel Executor:

```csharp
var executor = new ParallelTestExecutor();

var results = await executor.ExecuteScenarioAcrossBrowsersAsync(async (browser) =>
{
    // Your test logic
    await RunTestOnBrowser(browser);
    return true;  // return pass/fail
});

foreach (var result in results)
{
    Console.WriteLine($"{result.Key}: {result.Value.Passed}");
}
```

### Conditional Parallelization:

```csharp
// In test fixture
[TestFixture]
[Parallelizable(ParallelScope.Self)]
public class FastTests  // Can run in parallel
{
}

[TestFixture]
[NonParallelizable]
public class SlowTests  // Must run sequentially
{
}
```

---

## ?? NUnit Parallel Attributes

### Assembly Level:
```csharp
[assembly: Parallelizable(ParallelScope.Fixtures)]
[assembly: LevelOfParallelism(3)]
```

### Fixture Level:
```csharp
[TestFixture]
[Parallelizable(ParallelScope.All)]
public class MyTests { }
```

### Test Level:
```csharp
[Test]
[NonParallelizable]
public void CriticalTest() { }
```

### Scopes:

| Scope | Description | Use Case |
|-------|-------------|----------|
| `None` | No parallelism | Debugging |
| `Self` | Fixture runs with others in parallel | Default |
| `Children` | Tests within fixture run in parallel | Advanced |
| `Fixtures` | Fixtures run in parallel | **Recommended** |
| `All` | Everything parallel | Maximum speed |

---

## ?? Best Practices

### 1. **Start with Fixture-Level**
```csharp
[assembly: Parallelizable(ParallelScope.Fixtures)]
```

### 2. **Isolate Resources**
```csharp
// Each test gets its own
_browser = await BrowserFactory.CreateBrowserAsync(...);
_page = await _browser.NewPageAsync();
```

### 3. **Use Explicit Waits**
```csharp
await _page.WaitForLoadStateAsync(LoadState.NetworkIdle);
await _page.WaitForSelectorAsync("#element");
```

### 4. **Monitor Resource Usage**
```powershell
# Task Manager ? Performance
# Ensure CPU/Memory not maxed out
```

### 5. **Test Both Modes**
```powershell
# Parallel
.\run-parallel-tests.ps1

# Sequential
.\run-parallel-tests.ps1 -Sequential
```

---

## ?? Quick Commands

```powershell
# Parallel execution (default)
.\run-parallel-tests.ps1

# Sequential execution
.\run-parallel-tests.ps1 -Sequential

# Limit parallelism
.\run-parallel-tests.ps1 -MaxParallel 2

# Specific browsers
.\run-parallel-tests.ps1 -Browsers chromium,firefox

# With dotnet test
dotnet test --settings parallel.runsettings

# Check config
Get-Content parallelConfig.json | ConvertFrom-Json
```

---

## ? Summary

**What You Have:**
- ? Parallel execution at fixture level
- ? Configurable parallelism (JSON)
- ? PowerShell script with parallel support
- ? NUnit RunSettings configuration
- ? Assembly-level setup
- ? Thread-safe implementation
- ? Performance monitoring
- ? HTML reports with speedup metrics

**Benefits:**
- ? **3x faster** test execution
- ?? Better resource utilization
- ?? Concurrent browser testing
- ?? Scalable test execution
- ?? Flexible configuration
- ??? Thread-safe design

---

**? Your tests now run in parallel for significantly faster execution!**

Typical speedup: **2-3x faster** with proper configuration.
