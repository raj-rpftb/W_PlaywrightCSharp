# Allure Report Generation Script for Playwright .NET Tests
# Usage: .\generate-allure-report.ps1

Write-Host "=== Allure Report Generation for Playwright Tests ===" -ForegroundColor Cyan

# Step 1: Check if Allure CLI is installed
Write-Host "`nStep 1: Checking for Allure CLI..." -ForegroundColor Yellow
$allureInstalled = Get-Command allure -ErrorAction SilentlyContinue

if (-not $allureInstalled) {
    Write-Host "Allure CLI is not installed. Installing via Scoop..." -ForegroundColor Yellow
    
    # Check if Scoop is installed
    $scoopInstalled = Get-Command scoop -ErrorAction SilentlyContinue
    if (-not $scoopInstalled) {
        Write-Host "Installing Scoop package manager..." -ForegroundColor Yellow
        Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
    }
    
    # Install Allure
    scoop install allure
}

Write-Host "Allure CLI is available!" -ForegroundColor Green

# Step 2: Set environment variable and run tests
Write-Host "`nStep 2: Running tests with Allure reporting..." -ForegroundColor Yellow
$env:ALLURE_CONFIG = "allureConfig.json"

# Copy config to output directory
Copy-Item allureConfig.json bin\Debug\net9.0\ -Force

# Run tests
dotnet test --logger "console;verbosity=minimal"

# Step 3: Generate Allure report
Write-Host "`nStep 3: Generating Allure HTML report..." -ForegroundColor Yellow
$resultsPath = "bin\Debug\net9.0\allure-results"
$reportPath = "bin\Debug\net9.0\allure-report"

if (Test-Path $resultsPath) {
    allure generate $resultsPath -o $reportPath --clean
    Write-Host "Allure report generated at: $reportPath" -ForegroundColor Green
    
    # Step 4: Open report
    Write-Host "`nStep 4: Opening Allure report..." -ForegroundColor Yellow
    allure open $reportPath
} else {
    Write-Host "No Allure results found at: $resultsPath" -ForegroundColor Red
    Write-Host "Please check if tests ran successfully." -ForegroundColor Yellow
}
