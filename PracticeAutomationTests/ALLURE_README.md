# Allure Reporting Integration Guide

## Overview
This framework integrates Allure reporting for Playwright .NET 9 test automation with Reqnroll BDD.

## Prerequisites

### 1. Install Allure CLI

**Option A: Using Scoop (Windows - Recommended)**
```powershell
# Install Scoop (if not already installed)
Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression

# Install Allure
scoop install allure
```

**Option B: Using npm**
```bash
npm install -g allure-commandline
```

**Option C: Manual Installation**
1. Download Allure from: https://github.com/allure-framework/allure2/releases
2. Extract and add to PATH

### 2. Verify Installation
```powershell
allure --version
```

## Project Configuration

### Installed Packages
- `Allure.NUnit` (v2.14.1) - Allure integration for NUnit
- `Allure.Net.Commons` (v2.14.1) - Core Allure functionality

### Configuration File
`allureConfig.json` - Controls where Allure results are stored

```json
{
  "allure": {
    "directory": "allure-results"
  }
}
```

## Usage

### Method 1: Using PowerShell Script (Recommended)
```powershell
cd PracticeAutomationTests
.\generate-allure-report.ps1
```

This script will:
1. Check for Allure CLI installation
2. Run your tests with Allure reporting enabled
3. Generate HTML report
4. Open the report in your browser

### Method 2: Manual Steps

**Step 1: Set Environment Variable**
```powershell
$env:ALLURE_CONFIG = "allureConfig.json"
```

**Step 2: Copy Config to Output Directory**
```powershell
Copy-Item allureConfig.json bin\Debug\net9.0\
```

**Step 3: Run Tests**
```powershell
dotnet test
```

**Step 4: Generate Report**
```powershell
allure generate bin\Debug\net9.0\allure-results -o bin\Debug\net9.0\allure-report --clean
```

**Step 5: View Report**
```powershell
allure open bin\Debug\net9.0\allure-report
```

## Allure Features Implemented

### 1. Test Categorization
- **Suite**: `@AllureSuite("Login Tests")`
- **Feature**: `@AllureFeature("User Authentication")`
- **Tags**: Using Gherkin tags (`@login`, `@smoke`, `@regression`)

### 2. Step-by-Step Reporting
Each test step is decorated with `[AllureStep]` attribute:
```csharp
[AllureStep("Navigate to login page")]
public async Task GivenINavigateToTheLoginPage()
{
    await _page!.GotoAsync("https://practice.expandtesting.com/login");
}
```

### 3. Screenshots on Test Completion
Screenshots are automatically captured after each scenario:
```csharp
[AfterScenario]
public async Task AfterScenario()
{
    if (_page != null)
    {
        var screenshot = await _page.ScreenshotAsync();
        AllureApi.AddAttachment("Final Screenshot", "image/png", screenshot, ".png");
    }
}
```

### 4. Additional Attachments
You can add custom attachments using:
```csharp
AllureApi.AddAttachment("Custom Name", "mime/type", byteArray, ".extension");
```

## Report Features

### What You'll See in Allure Reports:
1. **Overview Dashboard**
   - Total tests count
   - Pass/Fail ratio
   - Execution timeline
   - Test duration statistics

2. **Suites View**
   - Tests organized by suite
   - Hierarchical structure

3. **Graphs**
   - Trend charts
   - Test execution timeline
   - Duration breakdown

4. **Behaviors**
   - Tests grouped by features
   - User story mapping

5. **Test Details**
   - Step-by-step execution
   - Screenshots
   - Timing information
   - Parameters
   - Error messages (if failed)

## Customization

### Adding More Attributes

**Severity:**
```csharp
[AllureSeverity(SeverityLevel.critical)]
```

**Owner:**
```csharp
[AllureOwner("QA Team")]
```

**Tags:**
```csharp
[AllureTag("smoke", "regression")]
```

**Description:**
```csharp
[AllureDescription("This test verifies the login functionality")]
```

**Links:**
```csharp
[AllureIssue("ISSUE-123")]
[AllureTms("TEST-456")]
```

### Adding Custom Steps in Code
```csharp
AllureApi.Step("Custom step name", () => {
    // Your code here
});
```

## Troubleshooting

### Issue: No Allure results generated
**Solution:**
- Ensure `ALLURE_CONFIG` environment variable is set
- Check that `allureConfig.json` is in the execution directory
- Verify Allure.NUnit package is installed

### Issue: Report shows no tests
**Solution:**
- Make sure tests ran successfully
- Check if `allure-results` directory contains JSON files
- Verify the directory path in `allureConfig.json`

### Issue: Screenshots not appearing
**Solution:**
- Ensure browser is running in non-headless mode (or adjust screenshot logic)
- Check `AfterScenario` method is executing
- Verify file permissions on output directory

## CI/CD Integration

### GitHub Actions Example
```yaml
- name: Run Tests with Allure
  run: |
    dotnet test
  env:
    ALLURE_CONFIG: allureConfig.json

- name: Get Allure history
  uses: actions/checkout@v2
  if: always()
  continue-on-error: true
  with:
    ref: gh-pages
    path: gh-pages

- name: Allure Report action from marketplace
  uses: simple-elf/allure-report-action@master
  if: always()
  with:
    allure_results: PracticeAutomationTests/bin/Debug/net9.0/allure-results
    allure_history: allure-history
```

### Azure DevOps Example
```yaml
- task: DotNetCoreCLI@2
  displayName: 'Run Tests'
  inputs:
    command: test
  env:
    ALLURE_CONFIG: allureConfig.json

- task: PublishAllureReport@1
  displayName: 'Publish Allure Report'
  inputs:
    resultsDir: 'PracticeAutomationTests/bin/Debug/net9.0/allure-results'
```

## Best Practices

1. **Clear Results Before Each Run**
   - Add cleanup in BeforeScenario if needed
   - Use `--clean` flag when generating reports

2. **Meaningful Step Names**
   - Use descriptive step names with parameters
   - Include expected outcomes in step descriptions

3. **Attach Evidence**
   - Screenshot on failure
   - Attach logs when relevant
   - Include API responses for integration tests

4. **Use Tags Effectively**
   - Tag tests by priority (@critical, @high, @medium, @low)
   - Tag by test type (@smoke, @regression, @integration)
   - Tag by feature area (@login, @checkout, @payment)

5. **Keep History**
   - Preserve allure-history directory for trend analysis
   - Store reports in artifact repository

## Resources

- **Allure Framework**: https://docs.qameta.io/allure/
- **Allure .NET**: https://github.com/allure-framework/allure-csharp
- **Playwright .NET**: https://playwright.dev/dotnet/
- **Reqnroll**: https://reqnroll.net/

## Support

For issues or questions:
1. Check the troubleshooting section above
2. Review Allure .NET documentation
3. Check project repository issues

---

**Note**: This integration uses Allure.NUnit 2.14.1 which may have limitations with Reqnroll-generated tests. For full Allure integration, consider implementing a custom test listener or using Allure's programmatic API throughout your test execution.
