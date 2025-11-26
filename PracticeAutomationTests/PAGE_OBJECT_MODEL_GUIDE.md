# ?? Page Object Model (POM) Implementation Guide

## Overview

Your Playwright .NET framework now implements the **Page Object Model (POM)** design pattern, making your tests more maintainable, reusable, and easier to understand.

---

## ? What is Page Object Model?

The Page Object Model is a design pattern that:
- **Encapsulates** page elements and actions in separate classes
- **Separates** test logic from page implementation details
- **Reduces** code duplication
- **Improves** test maintainability
- **Makes** tests more readable

### Before POM (Direct Playwright calls):
```csharp
// In test steps - tightly coupled
await _page.FillAsync("input[name='username']", "practice");
await _page.FillAsync("input[name='password']", "password");
await _page.ClickAsync("button[type='submit']");
```

### After POM (Clean abstraction):
```csharp
// In test steps - clean and readable
await _loginPage.LoginAsync("practice", "password");
```

---

## ?? Project Structure

```
PracticeAutomationTests/
??? Pages/
?   ??? BasePage.cs              # Base class for all pages
?   ??? HomePage.cs              # Homepage page object
?   ??? LoginPage.cs             # Login page object
?   ??? PageFactory.cs           # Factory to create page instances
??? Steps/
?   ??? CommonSteps.cs           # Shared steps (updated with PageFactory)
?   ??? HomepageSteps.cs         # Homepage tests (using HomePage POM)
?   ??? LoginSteps.cs            # Login tests (using LoginPage POM)
??? Features/
?   ??? Homepage.feature         # BDD scenarios
?   ??? Login.feature            # BDD scenarios
??? Infrastructure/
    ??? BrowserFactory.cs        # Browser management
```

---

## ??? Architecture

### 1. **BasePage.cs** - Abstract Base Class

Contains common functionality shared by all pages:

```csharp
public abstract class BasePage
{
    protected readonly IPage Page;
    protected readonly string BaseUrl = "https://practice.expandtesting.com";
    
    // Common methods:
    - NavigateToAsync(url)
    - GetCurrentUrl()
    - WaitForPageLoadAsync()
    - TakeScreenshotAsync()
    - IsElementVisibleAsync(selector)
    - GetTextContentAsync(selector)
    - ClickAsync(selector)
    - FillAsync(selector, value)
    - WaitForElementAsync(selector)
    - WaitForUrlAsync(urlPattern)
}
```

**Benefits:**
- ? DRY (Don't Repeat Yourself)
- ? Consistent behavior across all pages
- ? Easy to extend with new common methods

### 2. **HomePage.cs** - Homepage Page Object

Encapsulates homepage elements and actions:

```csharp
public class HomePage : BasePage
{
    // Locators (private constants)
    private const string HeadingSelector = "h1";
    private const string SubheadingSelector = "p.lead";
    private const string NavigationMenuSelector = "nav";
    
    // Methods (public API)
    + NavigateAsync()
    + GetHeadingTextAsync()
    + GetSubheadingTextAsync()
    + IsNavigationMenuVisibleAsync()
    + IsOnHomePage()
}
```

**Usage:**
```csharp
var homePage = new HomePage(page);
await homePage.NavigateAsync();
var heading = await homePage.GetHeadingTextAsync();
```

### 3. **LoginPage.cs** - Login Page Object

Encapsulates login page elements and actions:

```csharp
public class LoginPage : BasePage
{
    // Locators (private constants)
    private const string UsernameInputSelector = "input[name='username']";
    private const string PasswordInputSelector = "input[name='password']";
    private const string LoginButtonSelector = "button[type='submit']";
    
    // Methods (public API)
    + NavigateAsync()
    + GetPageHeadingAsync()
    + EnterUsernameAsync(username)
    + EnterPasswordAsync(password)
    + ClickLoginButtonAsync()
    + LoginAsync(username, password)      // Composite action
    + IsOnLoginPage()
    + WaitForSecureAreaAsync()
    + IsOnSecurePage()
    + GetFlashMessageAsync()
    + IsLogoutButtonVisibleAsync()
}
```

**Usage:**
```csharp
var loginPage = new LoginPage(page);
await loginPage.NavigateAsync();
await loginPage.LoginAsync("practice", "password");
Assert.That(await loginPage.IsOnSecurePage(), Is.True);
```

### 4. **PageFactory.cs** - Factory Pattern

Centralized creation of page objects:

```csharp
public class PageFactory
{
    private readonly IPage _page;
    
    public HomePage CreateHomePage() => new HomePage(_page);
    public LoginPage CreateLoginPage() => new LoginPage(_page);
    public IPage GetPage() => _page;
}
```

**Benefits:**
- ? Single point for page object creation
- ? Easy to extend with new pages
- ? Consistent initialization

---

## ?? How It Works

### Flow Diagram:

```
Test Scenario (Feature File)
    ?
Step Definition (LoginSteps.cs)
    ?
Get PageFactory from ScenarioContext
    ?
Create Page Object (LoginPage)
    ?
Call Page Object Methods
    ?
BasePage Protected Methods
    ?
Playwright IPage API
```

### Example Flow:

**1. Feature File (BDD):**
```gherkin
Given I navigate to the login page
When I enter username "practice" and password "SuperSecretPassword!"
Then I should be redirected to the secure page
```

**2. Step Definition:**
```csharp
[Given("I navigate to the login page")]
public async Task GivenINavigateToTheLoginPage()
{
    _loginPage = GetPageFactory().CreateLoginPage();
    await _loginPage.NavigateAsync();
}
```

**3. Page Object (LoginPage):**
```csharp
public async Task NavigateAsync()
{
    await NavigateToAsync(_pageUrl);  // BasePage method
}
```

**4. BasePage:**
```csharp
protected async Task NavigateToAsync(string url)
{
    await Page.GotoAsync(url);  // Playwright API
}
```

---

## ?? Key Benefits

### 1. **Maintainability**

**Before POM:**
```csharp
// If selector changes, update in 10 different test files
await _page.ClickAsync("button[type='submit']");  // Test 1
await _page.ClickAsync("button[type='submit']");  // Test 2
await _page.ClickAsync("button[type='submit']");  // Test 3
```

**After POM:**
```csharp
// Change once in LoginPage.cs, all tests updated automatically
await _loginPage.ClickLoginButtonAsync();  // All tests use this
```

### 2. **Reusability**

```csharp
// Composite actions - reuse complex workflows
public async Task LoginAsync(string username, string password)
{
    await EnterUsernameAsync(username);
    await EnterPasswordAsync(password);
    await ClickLoginButtonAsync();
}

// Use in multiple tests
await _loginPage.LoginAsync("user1", "pass1");
await _loginPage.LoginAsync("user2", "pass2");
```

### 3. **Readability**

**Before:**
```csharp
await _page.FillAsync("input[name='username']", "practice");
await _page.FillAsync("input[name='password']", "password");
await _page.ClickAsync("button[type='submit']");
await _page.WaitForURLAsync("**/secure");
var msg = await _page.TextContentAsync("#flash");
```

**After:**
```csharp
await _loginPage.LoginAsync("practice", "password");
await _loginPage.WaitForSecureAreaAsync();
var msg = await _loginPage.GetFlashMessageAsync();
```

### 4. **Separation of Concerns**

| Layer | Responsibility | Files |
|-------|---------------|-------|
| **Test Layer** | Test scenarios (BDD) | `*.feature` files |
| **Step Layer** | Test logic & assertions | `*Steps.cs` files |
| **Page Layer** | Page structure & actions | `*Page.cs` files |
| **Infrastructure** | Browser management | `BrowserFactory.cs` |

---

## ?? Usage Examples

### Example 1: Homepage Test

```csharp
[When("I navigate to the homepage")]
public async Task WhenINavigateToTheHomepage()
{
    _homePage = GetPageFactory().CreateHomePage();
    await _homePage.NavigateAsync();
}

[Then(@"I should see the heading ""(.*)""")]
public async Task ThenIShouldSeeTheHeading(string expectedHeading)
{
    var actualHeading = await _homePage.GetHeadingTextAsync();
    Assert.That(actualHeading, Does.Contain(expectedHeading));
}
```

### Example 2: Login Test

```csharp
[Given("I navigate to the login page")]
public async Task GivenINavigateToTheLoginPage()
{
    _loginPage = GetPageFactory().CreateLoginPage();
    await _loginPage.NavigateAsync();
}

[When(@"I enter username ""(.*)"" and password ""(.*)""")]
public async Task WhenIEnterUsernameAndPassword(string username, string password)
{
    await _loginPage.LoginAsync(username, password);
}

[Then("I should be redirected to the secure page")]
public async Task ThenIShouldBeRedirectedToTheSecurePage()
{
    await _loginPage.WaitForSecureAreaAsync();
    Assert.That(_loginPage.IsOnSecurePage(), Is.True);
}
```

---

## ?? Best Practices

### 1. **Use Meaningful Method Names**

? **Good:**
```csharp
await _loginPage.EnterUsernameAsync("practice");
await _loginPage.ClickLoginButtonAsync();
```

? **Bad:**
```csharp
await _loginPage.Input1("practice");
await _loginPage.Click();
```

### 2. **Keep Locators Private**

? **Good:**
```csharp
private const string LoginButtonSelector = "button[type='submit']";

public async Task ClickLoginButtonAsync()
{
    await ClickAsync(LoginButtonSelector);
}
```

? **Bad:**
```csharp
public const string LoginButton = "button[type='submit']";  // Exposed
```

### 3. **Create Composite Actions**

? **Good:**
```csharp
// High-level action
public async Task LoginAsync(string username, string password)
{
    await EnterUsernameAsync(username);
    await EnterPasswordAsync(password);
    await ClickLoginButtonAsync();
}
```

### 4. **One Page Object Per Page**

- `HomePage.cs` ? Homepage
- `LoginPage.cs` ? Login page
- `SecurePage.cs` ? Secure page (if needed)

### 5. **Inherit from BasePage**

```csharp
public class NewPage : BasePage
{
    public NewPage(IPage page) : base(page) { }
    
    // Page-specific methods
}
```

---

## ?? Adding New Pages

### Step 1: Create Page Object Class

```csharp
// Pages/ContactPage.cs
using Microsoft.Playwright;

namespace PracticeAutomationTests.Pages
{
    public class ContactPage : BasePage
    {
        // Locators
        private const string NameInputSelector = "#name";
        private const string EmailInputSelector = "#email";
        private const string MessageTextareaSelector = "#message";
        private const string SubmitButtonSelector = "button[type='submit']";
        
        // Page URL
        private readonly string _pageUrl;

        public ContactPage(IPage page) : base(page)
        {
            _pageUrl = $"{BaseUrl}/contact";
        }

        // Methods
        public async Task NavigateAsync()
        {
            await NavigateToAsync(_pageUrl);
        }

        public async Task FillContactFormAsync(string name, string email, string message)
        {
            await FillAsync(NameInputSelector, name);
            await FillAsync(EmailInputSelector, email);
            await FillAsync(MessageTextareaSelector, message);
        }

        public async Task SubmitFormAsync()
        {
            await ClickAsync(SubmitButtonSelector);
        }
    }
}
```

### Step 2: Add to PageFactory

```csharp
// Pages/PageFactory.cs
public ContactPage CreateContactPage()
{
    return new ContactPage(_page);
}
```

### Step 3: Use in Step Definitions

```csharp
// Steps/ContactSteps.cs
[When("I fill the contact form")]
public async Task WhenIFillTheContactForm()
{
    var contactPage = GetPageFactory().CreateContactPage();
    await contactPage.NavigateAsync();
    await contactPage.FillContactFormAsync("John", "john@email.com", "Hello");
    await contactPage.SubmitFormAsync();
}
```

---

## ?? Comparison

### Without POM:

**Pros:**
- Quick to start
- Less code initially

**Cons:**
- ? Tightly coupled tests
- ? Duplicate selectors
- ? Hard to maintain
- ? Changes ripple through all tests
- ? Less readable

### With POM:

**Pros:**
- ? Loose coupling
- ? Single source of truth for selectors
- ? Easy to maintain
- ? Changes isolated to page objects
- ? Highly readable
- ? Reusable components

**Cons:**
- Slightly more code initially
- Need to understand the pattern

**Verdict:** POM is worth it for any project with more than a few tests!

---

## ?? Advanced Patterns

### 1. **Fluent Interface (Method Chaining)**

```csharp
public class LoginPage : BasePage
{
    public LoginPage EnterUsername(string username)
    {
        FillAsync(UsernameInputSelector, username).Wait();
        return this;  // Return self for chaining
    }
    
    public LoginPage EnterPassword(string password)
    {
        FillAsync(PasswordInputSelector, password).Wait();
        return this;
    }
    
    public async Task<SecurePage> SubmitAsync()
    {
        await ClickLoginButtonAsync();
        return new SecurePage(Page);  // Navigate to next page
    }
}

// Usage:
var securePage = await loginPage
    .EnterUsername("practice")
    .EnterPassword("password")
    .SubmitAsync();
```

### 2. **Page Navigation Methods**

```csharp
public class LoginPage : BasePage
{
    public async Task<SecurePage> LoginAsAsync(string username, string password)
    {
        await LoginAsync(username, password);
        await WaitForSecureAreaAsync();
        return new SecurePage(Page);  // Return next page object
    }
}

// Usage:
var securePage = await loginPage.LoginAsAsync("user", "pass");
await securePage.VerifyWelcomeMessageAsync();
```

---

## ?? Testing the Implementation

### Run Tests:

```powershell
# All tests
dotnet test

# Specific test
dotnet test --filter "FullyQualifiedName~Homepage"

# Multi-browser
.\run-multi-browser-tests.ps1
```

### Verify Results:

```
Test running on: chromium

? VerifyHomepageDisplaysCorrectHeading - PASSED
? SuccessfulLoginWithValidCredentials - PASSED

Total: 2 tests, 100% passing
```

---

## ?? Resources

### Files to Reference:
- `Pages/BasePage.cs` - Base page implementation
- `Pages/HomePage.cs` - Homepage example
- `Pages/LoginPage.cs` - Login page example
- `Pages/PageFactory.cs` - Factory pattern
- `Steps/HomepageSteps.cs` - POM usage example
- `Steps/LoginSteps.cs` - POM usage example

### Design Patterns Used:
1. **Page Object Model** - Main pattern
2. **Factory Pattern** - PageFactory
3. **Inheritance** - BasePage
4. **Dependency Injection** - ScenarioContext
5. **Encapsulation** - Private locators

---

## ? Summary

**What You Have Now:**
- ? Page Object Model implemented
- ? BasePage with common methods
- ? HomePage and LoginPage objects
- ? PageFactory for object creation
- ? Updated step definitions using POM
- ? All tests passing with POM
- ? Clean, maintainable architecture

**Benefits:**
- ?? Maintainable - Change selectors in one place
- ?? Reusable - Share common page actions
- ?? Readable - Clear, intention-revealing code
- ?? Testable - Easy to unit test page objects
- ?? Scalable - Easy to add new pages

---

**?? Your framework now follows industry-standard Page Object Model pattern!**

All tests run successfully with improved code organization, maintainability, and readability.
