# ?? Multi-Browser Testing Guide

## Overview

Your Playwright .NET framework now supports running tests across multiple browsers without hardcoding browser configurations!

## ? What's Been Added

### 1. Configuration Files
- **`browserConfig.json`** - Central browser configuration
- **`TestConfiguration.cs`** - Configuration loader class
- **`BrowserFactory.cs`** - Browser creation factory

### 2. Scripts
- **`run-multi-browser-tests.ps1`** - Run tests on multiple browsers

### 3. Updated Files
- **`LoginSteps.cs`** - Now uses BrowserFactory
- **`PracticeAutomationTests.csproj`** - Includes browser config

---

## ?? Browser Configuration (browserConfig.json)

```json
{
  "browsers": [
    {
      "name": "chromium",
      "enabled": true,
      "headless": false,
      "slowMo": 0
    },
    {
      "name": "firefox",
      "enabled": true,
      "headless": false,
      "slowMo": 0
    },
    {
      "name": "webkit",
      "enabled": true,
      "headless": false,
      "slowMo": 0
    }
  ],
  "defaultBrowser": "chromium",
  "parallelExecution": false,
  "screenshotOnFailure": true
}
```

### Configuration Options:

| Property | Type | Description | Default |
|----------|------|-------------|---------|
| `name` | string | Browser name (chromium/firefox/webkit) | - |
| `enabled` | bool | Enable/disable browser | true |
| `headless` | bool | Run in headless mode | false |
| `slowMo` | int | Slow down operations (ms) | 0 |
| `defaultBrowser` | string | Default browser to use | "chromium" |

---

## ?? Running Tests

### Method 1: Run on All Enabled Browsers

```powershell
.\run-multi-browser-tests.ps1
```

This will:
- ? Read `browserConfig.json`
- ? Run tests on all enabled browsers
- ? Display results for each browser
- ? Generate multi-browser HTML report
- ? Show summary statistics

### Method 2: Run on Specific Browsers

```powershell
# Test only on Chromium and Firefox
.\run-multi-browser-tests.ps1 -Browsers chromium,firefox

# Test only on WebKit
.\run-multi-browser-tests.ps1 -Browsers webkit
```

### Method 3: Run with Parallel Execution

```powershell
.\run-multi-browser-tests.ps1 -Parallel
```

**Note:** Parallel execution is faster but may require more system resources.

### Method 4: Run Single Browser (Traditional)

```powershell
# Set browser via environment variable
$env:BROWSER = "firefox"
dotnet test

# Or use default browser from config
dotnet test
```

---

## ?? Customizing Browser Behavior

### Enable/Disable Browsers

Edit `browserConfig.json`:

```json
{
  "browsers": [
    {
      "name": "chromium",
      "enabled": true    // ? Will run
    },
    {
      "name": "firefox",
      "enabled": false   // ? Will skip
    },
    {
      "name": "webkit",
      "enabled": true    // ? Will run
    }
  ]
}
```

### Headless Mode

```json
{
  "name": "chromium",
  "enabled": true,
  "headless": true    // Run without UI
}
```

**Use Cases:**
- CI/CD pipelines (faster execution)
- Background testing
- Resource-constrained environments

### Slow Motion (Debug Mode)

```json
{
  "name": "chromium",
  "enabled": true,
  "slowMo": 500    // 500ms delay between actions
}
```

**Use Cases:**
- Debugging test failures
- Creating demo videos
- Understanding test flow

---

## ?? Test Results

### Console Output

```
=== Multi-Browser Test Execution ===

Testing all enabled browsers: chromium, firefox, webkit

========================================
Testing on: chromium
========================================
? chromium - All tests passed (1/1)

========================================
Testing on: firefox
========================================
? firefox - All tests passed (1/1)

========================================
Testing on: webkit
========================================
? webkit - All tests passed (1/1)

========================================
SUMMARY
========================================

? chromium : 1/1 passed
? firefox : 1/1 passed
? webkit : 1/1 passed

Total Tests: 3
Total Passed: 3
Total Failed: 0
Success Rate: 100%
```

### HTML Report

Generated at: `bin\Debug\net9.0\multi-browser-report.html`

**Features:**
- Browser-by-browser breakdown
- Visual pass/fail indicators
- Success rate statistics
- Timestamp of execution

---

## ?? Advanced Usage

### Environment Variable Override

```powershell
# Run with specific browser (overrides config)
$env:BROWSER = "webkit"
dotnet test

# Reset to default
Remove-Item env:BROWSER
```

### CI/CD Integration

#### GitHub Actions

```yaml
name: Multi-Browser Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        browser: [chromium, firefox, webkit]
    
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup .NET
        uses: actions/setup-dotnet@v3
        with:
          dotnet-version: '9.0.x'
      
      - name: Install Playwright
        run: |
          dotnet build
          pwsh bin/Debug/net9.0/playwright.ps1 install
      
      - name: Run Tests
        env:
          BROWSER: ${{ matrix.browser }}
        run: dotnet test
```

#### Azure DevOps

```yaml
trigger:
  - main

pool:
  vmImage: 'ubuntu-latest'

strategy:
  matrix:
    chromium:
      browserName: 'chromium'
    firefox:
      browserName: 'firefox'
    webkit:
      browserName: 'webkit'

steps:
  - task: UseDotNet@2
    inputs:
      version: '9.0.x'
  
  - script: |
      dotnet build
      pwsh bin/Debug/net9.0/playwright.ps1 install
    displayName: 'Install Playwright'
  
  - script: |
      export BROWSER=$(browserName)
      dotnet test
    displayName: 'Run Tests on $(browserName)'
```

---

## ?? Best Practices

### 1. **Choose the Right Browsers**

```json
{
  "browsers": [
    { "name": "chromium", "enabled": true },   // Chrome/Edge users
    { "name": "firefox", "enabled": true },    // Firefox users
    { "name": "webkit", "enabled": true }      // Safari users (important for Mac/iOS)
  ]
}
```

**Recommendation:** Always test on all three for maximum coverage.

### 2. **Use Headless in CI/CD**

For CI/CD pipelines, enable headless mode:

```json
{
  "name": "chromium",
  "enabled": true,
  "headless": true   // Faster in CI
}
```

For local development, keep it false for visual debugging.

### 3. **Parallel vs Sequential**

**Sequential (Default):**
- ? Easier to debug
- ? More stable
- ? Slower execution

**Parallel:**
- ? Faster execution
- ? Harder to debug
- ? Requires more resources

### 4. **Browser-Specific Handling**

If you need browser-specific logic:

```csharp
[When("I perform browser-specific action")]
public async Task BrowserSpecificAction()
{
    var browser = Environment.GetEnvironmentVariable("BROWSER") ?? "chromium";
    
    if (browser == "webkit")
    {
        // Safari-specific handling
        await _page!.WaitForTimeoutAsync(500);
    }
    
    await _page!.ClickAsync("#button");
}
```

---

## ?? Troubleshooting

### Issue: Browser Not Found

**Error:** `Browser executable doesn't exist`

**Solution:**
```powershell
# Install browsers
dotnet build
pwsh bin\Debug\net9.0\playwright.ps1 install
```

### Issue: Configuration Not Loading

**Error:** Tests use default browser instead of config

**Solution:**
1. Ensure `browserConfig.json` is in the project root
2. Check `PracticeAutomationTests.csproj` includes:
```xml
<None Update="browserConfig.json">
  <CopyToOutputDirectory>PreserveNewest</CopyToOutputDirectory>
</None>
```
3. Rebuild project: `dotnet build`

### Issue: Tests Fail on Specific Browser

**Debugging Steps:**
1. Run that browser individually:
```powershell
$env:BROWSER = "firefox"
dotnet test --logger "console;verbosity=detailed"
```

2. Enable slow motion for that browser:
```json
{
  "name": "firefox",
  "slowMo": 1000
}
```

3. Check browser-specific selectors/behavior

---

## ?? Performance Tips

### 1. **Optimize Browser Count**

Test on critical browsers first:
- Development: Chromium only
- Pre-commit: Chromium + Firefox
- CI/CD: All browsers

### 2. **Use Headless in CI**

Speeds up execution by 20-30%:
```json
{
  "headless": true
}
```

### 3. **Parallel Execution**

For large test suites:
```powershell
.\run-multi-browser-tests.ps1 -Parallel
```

### 4. **Browser Caching**

Playwright caches browsers after first install. No need to reinstall.

---

## ?? Code Examples

### Custom Browser Configuration in Tests

```csharp
using PracticeAutomationTests.Infrastructure;

[BeforeScenario]
public async Task Setup()
{
    var playwright = await Playwright.CreateAsync();
    
    // Use specific browser
    _browser = await BrowserFactory.CreateBrowserAsync(playwright, "firefox");
    
    // Or use all enabled browsers
    var browsers = await BrowserFactory.CreateAllEnabledBrowsersAsync(playwright);
    
    // Get enabled browser names
    var enabledBrowsers = BrowserFactory.GetEnabledBrowserNames();
}
```

### Dynamic Browser Selection

```csharp
[Test]
[TestCase("chromium")]
[TestCase("firefox")]
[TestCase("webkit")]
public async Task TestOnMultipleBrowsers(string browserName)
{
    var playwright = await Playwright.CreateAsync();
    var browser = await BrowserFactory.CreateBrowserAsync(playwright, browserName);
    var page = await browser.NewPageAsync();
    
    // Your test logic
    
    await browser.CloseAsync();
}
```

---

## ?? Summary

You now have a flexible, configuration-driven multi-browser testing framework!

### ? Benefits:

1. **No Hardcoding** - All browser settings in `browserConfig.json`
2. **Easy Switching** - Change browsers without code changes
3. **Parallel Execution** - Run multiple browsers simultaneously
4. **CI/CD Ready** - Environment variable override support
5. **Comprehensive Reports** - Multi-browser HTML reports
6. **Flexible Configuration** - Enable/disable browsers on the fly

### ?? Quick Reference Files:

| File | Purpose |
|------|---------|
| `browserConfig.json` | Browser settings |
| `run-multi-browser-tests.ps1` | Multi-browser test runner |
| `Configuration/TestConfiguration.cs` | Config loader |
| `Infrastructure/BrowserFactory.cs` | Browser creator |

### ?? Quick Start:

```powershell
# 1. Configure browsers in browserConfig.json
# 2. Run tests on all browsers
.\run-multi-browser-tests.ps1

# 3. View multi-browser report
# Opens automatically at: bin\Debug\net9.0\multi-browser-report.html
```

---

**?? Happy Multi-Browser Testing!**

For more information, see the other documentation files:
- `HTML_REPORT_GUIDE.md` - HTML reporting
- `ALLURE_README.md` - Allure reporting
- Project README - General setup
