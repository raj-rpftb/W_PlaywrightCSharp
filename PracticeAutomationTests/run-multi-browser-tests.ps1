# Run Tests on Multiple Browsers
# This script runs your tests across all enabled browsers

param(
    [string[]]$Browsers = @(),  # Specific browsers to test (empty = all enabled)
    [switch]$Parallel = $false,  # Run browsers in parallel
    [switch]$GenerateReport = $true  # Generate HTML report
)

Write-Host "=== Multi-Browser Test Execution ===" -ForegroundColor Cyan
Write-Host ""

# Load browser configuration
$configPath = "browserConfig.json"
if (-not (Test-Path $configPath)) {
    Write-Host "Error: browserConfig.json not found!" -ForegroundColor Red
    exit 1
}

$config = Get-Content $configPath | ConvertFrom-Json

# Determine which browsers to test
$browsersToTest = @()
if ($Browsers.Count -gt 0) {
    # Use specified browsers
    $browsersToTest = $Browsers
    Write-Host "Testing specified browsers: $($browsersToTest -join ', ')" -ForegroundColor Yellow
} else {
    # Use all enabled browsers from config
    $browsersToTest = $config.browsers | Where-Object { $_.enabled } | ForEach-Object { $_.name }
    Write-Host "Testing all enabled browsers: $($browsersToTest -join ', ')" -ForegroundColor Yellow
}

Write-Host ""

# Results tracking
$results = @{}
$totalTests = 0
$totalPassed = 0
$totalFailed = 0

# Function to run tests for a browser
function Run-BrowserTests {
    param([string]$Browser)
    
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Testing on: $Browser" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    
    $env:BROWSER = $Browser
    $testOutput = dotnet test --logger "console;verbosity=normal" 2>&1 | Out-String
    
    # Parse results
    $passed = if ($testOutput -match "Passed:\s+(\d+)") { [int]$matches[1] } else { 0 }
    $failed = if ($testOutput -match "Failed:\s+(\d+)") { [int]$matches[1] } else { 0 }
    $total = $passed + $failed
    
    $results[$Browser] = @{
        Passed = $passed
        Failed = $failed
        Total = $total
        Output = $testOutput
    }
    
    if ($failed -eq 0) {
        Write-Host "? $Browser - All tests passed ($passed/$total)" -ForegroundColor Green
    } else {
        Write-Host "? $Browser - Some tests failed ($passed/$total passed, $failed failed)" -ForegroundColor Red
    }
    
    Write-Host ""
}

# Run tests
if ($Parallel) {
    Write-Host "Running tests in PARALLEL mode..." -ForegroundColor Yellow
    Write-Host ""
    
    $jobs = @()
    foreach ($browser in $browsersToTest) {
        $jobs += Start-Job -ScriptBlock {
            param($browserName)
            $env:BROWSER = $browserName
            dotnet test --logger "console;verbosity=minimal"
        } -ArgumentList $browser
    }
    
    # Wait for all jobs
    $jobs | Wait-Job | Out-Null
    
    # Collect results
    foreach ($job in $jobs) {
        $output = Receive-Job $job
        $browser = $job.Name
        # Parse output...
        Remove-Job $job
    }
} else {
    Write-Host "Running tests in SEQUENTIAL mode..." -ForegroundColor Yellow
    Write-Host ""
    
    foreach ($browser in $browsersToTest) {
        Run-BrowserTests -Browser $browser
        
        # Update totals
        $totalTests += $results[$browser].Total
        $totalPassed += $results[$browser].Passed
        $totalFailed += $results[$browser].Failed
    }
}

# Summary
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SUMMARY" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

foreach ($browser in $browsersToTest) {
    $result = $results[$browser]
    $status = if ($result.Failed -eq 0) { "?" } else { "?" }
    $color = if ($result.Failed -eq 0) { "Green" } else { "Red" }
    
    Write-Host "$status $browser : $($result.Passed)/$($result.Total) passed" -ForegroundColor $color
}

Write-Host ""
Write-Host "Total Tests: $totalTests" -ForegroundColor White
Write-Host "Total Passed: $totalPassed" -ForegroundColor Green
Write-Host "Total Failed: $totalFailed" -ForegroundColor $(if ($totalFailed -eq 0) { "Green" } else { "Red" })

$successRate = if ($totalTests -gt 0) { [math]::Round(($totalPassed / $totalTests) * 100, 2) } else { 0 }
Write-Host "Success Rate: $successRate%" -ForegroundColor $(if ($successRate -eq 100) { "Green" } else { "Yellow" })

Write-Host ""

# Generate report if requested
if ($GenerateReport) {
    Write-Host "Generating multi-browser HTML report..." -ForegroundColor Yellow
    
    # Create enhanced report with browser breakdown
    $reportContent = @"
<!DOCTYPE html>
<html>
<head>
    <title>Multi-Browser Test Report</title>
    <style>
        body { font-family: Arial; background: #f5f5f5; padding: 20px; }
        .container { max-width: 1200px; margin: 0 auto; background: white; padding: 30px; border-radius: 8px; }
        h1 { color: #333; }
        .browser-results { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 20px; margin-top: 20px; }
        .browser-card { border: 2px solid #ddd; padding: 20px; border-radius: 8px; }
        .browser-card.pass { border-color: #28a745; }
        .browser-card.fail { border-color: #dc3545; }
        .browser-name { font-size: 24px; font-weight: bold; margin-bottom: 10px; }
        .stats { font-size: 18px; }
        .pass-text { color: #28a745; }
        .fail-text { color: #dc3545; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Multi-Browser Test Report</h1>
        <p>Generated: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")</p>
        <h2>Summary</h2>
        <p>Total Tests: $totalTests | Passed: <span class="pass-text">$totalPassed</span> | Failed: <span class="fail-text">$totalFailed</span></p>
        <p>Success Rate: $successRate%</p>
        <div class="browser-results">
"@

    foreach ($browser in $browsersToTest) {
        $result = $results[$browser]
        $cardClass = if ($result.Failed -eq 0) { "pass" } else { "fail" }
        
        $reportContent += @"
            <div class="browser-card $cardClass">
                <div class="browser-name">$browser</div>
                <div class="stats">
                    <p>Total: $($result.Total)</p>
                    <p class="pass-text">Passed: $($result.Passed)</p>
                    <p class="fail-text">Failed: $($result.Failed)</p>
                </div>
            </div>
"@
    }

    $reportContent += @"
        </div>
    </div>
</body>
</html>
"@

    $reportPath = "bin\Debug\net9.0\multi-browser-report.html"
    $reportContent | Out-File -FilePath $reportPath -Encoding UTF8
    
    Write-Host "Report saved to: $reportPath" -ForegroundColor Green
    Write-Host "Opening report..." -ForegroundColor Yellow
    Start-Process $reportPath
}

Write-Host ""
Write-Host "=== Multi-Browser Testing Complete ===" -ForegroundColor Cyan

# Exit with error code if any tests failed
if ($totalFailed -gt 0) {
    exit 1
}
