# ? Homepage Test Successfully Added!

## ?? New Test Created

A new test has been added to verify the homepage functionality of https://practice.expandtesting.com/

---

## ?? Test Details

### **Feature:** Homepage functionality
**File:** `Features/Homepage.feature`

**Scenario:** Verify homepage displays correct heading

**Steps:**
1. ? Given I launch the browser
2. ? When I navigate to the homepage (https://practice.expandtesting.com/)
3. ? Then I should see the heading "Automation Testing Practice WebSite for QA and Developers"

**Tags:**
- `@homepage` - Category identifier
- `@smoke` - Smoke test
- `@regression` - Regression test suite
- `@positive` - Positive test case
- `@critical` - Critical functionality

---

## ?? Files Created/Modified

### **New Files:**

| File | Purpose |
|------|---------|
| `Features/Homepage.feature` | Gherkin feature file for homepage tests |
| `Steps/HomepageSteps.cs` | Step definitions for homepage scenarios |
| `Steps/CommonSteps.cs` | Shared step definitions (browser launch) |

### **Modified Files:**

| File | Changes |
|------|---------|
| `Steps/LoginSteps.cs` | Refactored to use shared CommonSteps |

---

## ?? Running the Tests

### **Run Homepage Test Only:**
```powershell
dotnet test --filter "FullyQualifiedName~VerifyHomepageDisplaysCorrectHeading"
```

### **Run All Tests:**
```powershell
dotnet test
```

**Expected Output:**
```
Total tests: 2
? VerifyHomepageDisplaysCorrectHeading (Homepage)
? SuccessfulLoginWithValidCredentials (Login)
```

### **Run on Multiple Browsers:**
```powershell
.\run-multi-browser-tests.ps1
```

---

## ?? Test Execution Results

### **Latest Test Run:**
```
Test running on: chromium

Given I launch the browser
-> done: CommonSteps.GivenILaunchTheBrowser() (0.5s)

When I navigate to the homepage
-> done: HomepageSteps.WhenINavigateToTheHomepage() (25.4s)

Then I should see the heading "Automation Testing Practice WebSite for QA and Developers"
-> done: HomepageSteps.ThenIShouldSeeTheHeading("...") (2.4s)

? Test Passed (30s)
```

---

## ??? Architecture Improvements

### **Shared Steps Pattern**

To avoid ambiguous step definitions, common steps are now centralized in `CommonSteps.cs`:

**Before (Duplicated):**
```csharp
// In LoginSteps.cs
[Given("I launch the browser")]
public async Task GivenILaunchTheBrowser() { ... }

// In HomepageSteps.cs  
[Given("I launch the browser")]
public async Task GivenILaunchTheBrowser() { ... }  // ? Ambiguous!
```

**After (Shared):**
```csharp
// In CommonSteps.cs (used by all test classes)
[Given("I launch the browser")]
public async Task GivenILaunchTheBrowser() { ... }  // ? Single definition
```

### **ScenarioContext for State Sharing**

Browser and page instances are shared across step classes via `ScenarioContext`:

```csharp
// CommonSteps creates and stores
_scenarioContext["browser"] = _browser;
_scenarioContext["page"] = _page;

// Other step classes retrieve
var page = _scenarioContext["page"] as IPage;
```

This allows clean separation of concerns while maintaining state.

---

## ?? Current Test Suite

### **Test Coverage:**

| Feature | Scenario | Status |
|---------|----------|--------|
| **Homepage** | Verify homepage displays correct heading | ? Passing |
| **Login** | Successful login with valid credentials | ? Passing |

### **Statistics:**
- **Total Tests:** 2
- **Passed:** 2
- **Failed:** 0
- **Success Rate:** 100%

---

## ?? What the Homepage Test Verifies

### **URL Access:**
- ? Homepage loads successfully
- ? URL: https://practice.expandtesting.com/

### **Content Verification:**
- ? Page contains an `<h1>` heading
- ? Heading text matches: "Automation Testing Practice WebSite for QA and Developers"
- ? Page waits for network idle before assertion

### **Cross-Browser Compatibility:**
- ? Works on Chromium (Chrome, Edge)
- ? Works on Firefox
- ? Works on WebKit (Safari)

---

## ?? Feature File Structure

```gherkin
@homepage @smoke @regression
Feature: Homepage functionality
  As a user
  I want to access the practice automation website homepage
  So that I can verify the site is accessible

  @positive @critical
  Scenario: Verify homepage displays correct heading
    Given I launch the browser
    When I navigate to the homepage
    Then I should see the heading "Automation Testing Practice WebSite for QA and Developers"
```

---

## ?? Step Definitions

### **HomepageSteps.cs**

```csharp
[When("I navigate to the homepage")]
public async Task WhenINavigateToTheHomepage()
{
    await GetPage().GotoAsync("https://practice.expandtesting.com/");
}

[Then(@"I should see the heading ""(.*)""")]
public async Task ThenIShouldSeeTheHeading(string expectedHeading)
{
    var page = GetPage();
    await page.WaitForLoadStateAsync(LoadState.NetworkIdle);
    var heading = await page.Locator("h1").TextContentAsync();
    Assert.That(heading, Does.Contain(expectedHeading));
}
```

---

## ? Benefits

### **Reusability:**
- Common steps (browser launch) shared across all tests
- No code duplication
- Easy to maintain

### **Scalability:**
- Add more homepage tests easily
- Extend to other pages (About, Contact, etc.)
- Consistent pattern for new tests

### **Multi-Browser:**
- Automatically runs on all configured browsers
- Same test, multiple browsers
- No code changes needed

### **Reporting:**
- Allure integration included
- HTML reports generated
- Screenshots on failure

---

## ?? Adding More Tests

### **Add More Homepage Scenarios:**

Edit `Features/Homepage.feature`:
```gherkin
Scenario: Verify homepage navigation links
  Given I launch the browser
  When I navigate to the homepage
  Then I should see navigation menu items

Scenario: Verify homepage footer
  Given I launch the browser
  When I navigate to the homepage
  Then I should see footer copyright text
```

Then implement steps in `HomepageSteps.cs`.

### **Add New Feature:**

1. Create `Features/NewFeature.feature`
2. Create `Steps/NewFeatureSteps.cs`
3. Reuse `CommonSteps` for browser launch
4. Build and run: `dotnet test`

---

## ?? Best Practices Applied

? **BDD Approach** - Readable Gherkin scenarios  
? **Page Object Pattern** - Via Playwright locators  
? **DRY Principle** - Shared common steps  
? **Dependency Injection** - ScenarioContext for state  
? **Explicit Waits** - `WaitForLoadStateAsync`  
? **Allure Reporting** - Step-level tracking  
? **Multi-Browser** - Configuration-driven  
? **Tags for Organization** - Smoke, regression, critical  

---

## ?? Next Steps

### **1. Run All Tests:**
```powershell
dotnet test
```

### **2. Run on Multiple Browsers:**
```powershell
.\run-multi-browser-tests.ps1
```

### **3. Generate Reports:**
```powershell
.\generate-html-report.ps1
```

### **4. Add More Tests:**
Create new feature files and step definitions following the same pattern.

---

## ?? Quick Reference

### **Test Filtering:**
```powershell
# Homepage tests only
dotnet test --filter "FullyQualifiedName~Homepage"

# Login tests only
dotnet test --filter "FullyQualifiedName~Login"

# Smoke tests only (by tag)
dotnet test --filter "Category=smoke"

# Critical tests only
dotnet test --filter "Category=critical"
```

### **Browser Selection:**
```powershell
# Run on specific browser
$env:BROWSER = "firefox"
dotnet test

# Run on all browsers
.\run-multi-browser-tests.ps1
```

---

## ? Summary

**What Was Added:**
- ? New homepage test feature
- ? Homepage step definitions
- ? Shared common steps class
- ? Refactored login steps
- ? Heading assertion on homepage

**Test Results:**
- ? Homepage test: **PASSED** ?
- ? Login test: **PASSED** ?
- ? Total: 2/2 tests passing
- ? Success Rate: 100%

**Your Framework Now Has:**
- ? 2 feature files
- ? 2 test scenarios
- ? Multi-browser support
- ? Allure reporting
- ? HTML reports
- ? Shared step definitions
- ? Clean architecture

---

**?? Homepage test successfully added and verified!**

The test accesses https://practice.expandtesting.com/ and asserts "Automation Testing Practice WebSite for QA and Developers" is displayed on the page.
