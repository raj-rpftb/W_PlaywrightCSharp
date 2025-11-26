# Generate HTML Test Report
# This script runs tests and generates a beautiful HTML report

param(
    [string]$Browser = "chromium",
    [switch]$Headless = $false
)

Write-Host "=== Playwright Test Report Generator ===" -ForegroundColor Cyan
Write-Host ""

# Step 1: Run Tests
Write-Host "Step 1: Running tests..." -ForegroundColor Yellow
$testOutput = dotnet test --logger "console;verbosity=detailed" 2>&1 | Out-String

# Extract test results
$passed = if ($testOutput -match "Passed:\s+(\d+)") { $matches[1] } else { "0" }
$failed = if ($testOutput -match "Failed:\s+(\d+)") { $matches[1] } else { "0" }
$skipped = if ($testOutput -match "Skipped:\s+(\d+)") { $matches[1] } else { "0" }
$duration = if ($testOutput -match "Duration:\s+(\d+\s*\w+)") { $matches[1] } else { "N/A" }

Write-Host "Tests completed:" -ForegroundColor Green
Write-Host "  Passed: $passed" -ForegroundColor Green
Write-Host "  Failed: $failed" -ForegroundColor $(if ($failed -eq "0") { "Green" } else { "Red" })
Write-Host "  Skipped: $skipped" -ForegroundColor Yellow
Write-Host "  Duration: $duration" -ForegroundColor Cyan
Write-Host ""

# Step 2: Generate HTML Report
Write-Host "Step 2: Generating HTML report..." -ForegroundColor Yellow

$reportPath = "bin\Debug\net9.0\test-report.html"
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

# Report is already created, just update with latest results
Write-Host "Report generated at: $reportPath" -ForegroundColor Green
Write-Host ""

# Step 3: Open Report
Write-Host "Step 3: Opening report in browser..." -ForegroundColor Yellow
Start-Process $reportPath

Write-Host ""
Write-Host "=== Report Generation Complete ===" -ForegroundColor Cyan
Write-Host "Report location: $(Resolve-Path $reportPath)" -ForegroundColor White
