# Parallel Test Execution Script
# Runs tests across multiple browsers in parallel for faster execution

param(
    [string[]]$Browsers = @(),          # Specific browsers to test
    [switch]$Sequential = $false,       # Force sequential execution
    [int]$MaxParallel = 3,             # Maximum parallel threads
    [switch]$GenerateReport = $true    # Generate HTML report
)

Write-Host "=== Parallel Test Execution ===" -ForegroundColor Cyan
Write-Host ""

# Load browser configuration
$configPath = "browserConfig.json"
if (-not (Test-Path $configPath)) {
    Write-Host "Error: browserConfig.json not found!" -ForegroundColor Red
    exit 1
}

$config = Get-Content $configPath | ConvertFrom-Json

# Load parallel configuration
$parallelConfigPath = "parallelConfig.json"
$parallelConfig = $null
if (Test-Path $parallelConfigPath) {
    $parallelConfig = Get-Content $parallelConfigPath | ConvertFrom-Json
}

# Determine execution mode
$isParallel = -not $Sequential
if ($parallelConfig -and -not $parallelConfig.parallelExecution.enabled) {
    $isParallel = $false
}

# Determine browsers to test
$browsersToTest = @()
if ($Browsers.Count -gt 0) {
    $browsersToTest = $Browsers
    Write-Host "Testing specified browsers: $($browsersToTest -join ', ')" -ForegroundColor Yellow
} else {
    $browsersToTest = $config.browsers | Where-Object { $_.enabled } | ForEach-Object { $_.name }
    Write-Host "Testing all enabled browsers: $($browsersToTest -join ', ')" -ForegroundColor Yellow
}

Write-Host "Execution Mode: $(if ($isParallel) { 'PARALLEL' } else { 'SEQUENTIAL' })" -ForegroundColor $(if ($isParallel) { 'Green' } else { 'Yellow' })
if ($isParallel) {
    Write-Host "Max Parallel Threads: $MaxParallel" -ForegroundColor Green
}
Write-Host ""

# Results tracking
$results = @{}
$totalTests = 0
$totalPassed = 0
$totalFailed = 0
$startTime = Get-Date

# Function to run tests for a browser
function Run-BrowserTests {
    param(
        [string]$Browser,
        [int]$ThreadId = 0
    )
    
    $threadPrefix = if ($isParallel) { "[Thread $ThreadId]" } else { "" }
    
    Write-Host "$threadPrefix ========================================" -ForegroundColor Cyan
    Write-Host "$threadPrefix Testing on: $Browser" -ForegroundColor Cyan
    Write-Host "$threadPrefix ========================================" -ForegroundColor Cyan
    
    $env:BROWSER = $Browser
    $browserStartTime = Get-Date
    
    try {
        $testOutput = dotnet test --logger "console;verbosity=minimal" --no-build 2>&1 | Out-String
        
        $browserEndTime = Get-Date
        $browserDuration = ($browserEndTime - $browserStartTime).TotalSeconds
        
        # Parse results
        $passed = if ($testOutput -match "Passed:\s+(\d+)") { [int]$matches[1] } else { 0 }
        $failed = if ($testOutput -match "Failed:\s+(\d+)") { [int]$matches[1] } else { 0 }
        $total = $passed + $failed
        
        return @{
            Browser = $Browser
            Passed = $passed
            Failed = $failed
            Total = $total
            Duration = $browserDuration
            Output = $testOutput
            Success = ($failed -eq 0)
        }
    }
    catch {
        Write-Host "$threadPrefix Error running tests on $Browser : $_" -ForegroundColor Red
        return @{
            Browser = $Browser
            Passed = 0
            Failed = 1
            Total = 1
            Duration = 0
            Output = $_.Exception.Message
            Success = $false
        }
    }
}

# Execute tests
if ($isParallel) {
    Write-Host "Running tests in PARALLEL mode with $MaxParallel threads..." -ForegroundColor Green
    Write-Host ""
    
    # Build first to avoid parallel build issues
    Write-Host "Building project..." -ForegroundColor Yellow
    dotnet build --no-restore | Out-Null
    Write-Host "Build complete!" -ForegroundColor Green
    Write-Host ""
    
    # Run tests in parallel using PowerShell jobs
    $jobs = @()
    $threadId = 1
    
    foreach ($browser in $browsersToTest) {
        $job = Start-Job -ScriptBlock {
            param($browserName, $tid, $scriptPath)
            
            Set-Location (Split-Path $scriptPath -Parent)
            
            $env:BROWSER = $browserName
            $startTime = Get-Date
            
            $testOutput = dotnet test --logger "console;verbosity=minimal" --no-build 2>&1 | Out-String
            
            $endTime = Get-Date
            $duration = ($endTime - $startTime).TotalSeconds
            
            $passed = if ($testOutput -match "Passed:\s+(\d+)") { [int]$matches[1] } else { 0 }
            $failed = if ($testOutput -match "Failed:\s+(\d+)") { [int]$matches[1] } else { 0 }
            $total = $passed + $failed
            
            return @{
                Browser = $browserName
                ThreadId = $tid
                Passed = $passed
                Failed = $failed
                Total = $total
                Duration = $duration
                Success = ($failed -eq 0)
            }
        } -ArgumentList $browser, $threadId, $PSScriptRoot
        
        $jobs += @{
            Job = $job
            Browser = $browser
            ThreadId = $threadId
        }
        
        $threadId++
        
        # Throttle parallel execution
        while (($jobs | Where-Object { $_.Job.State -eq 'Running' }).Count -ge $MaxParallel) {
            Start-Sleep -Milliseconds 500
        }
    }
    
    # Wait for all jobs to complete
    Write-Host "Waiting for all tests to complete..." -ForegroundColor Yellow
    
    foreach ($jobInfo in $jobs) {
        $job = $jobInfo.Job
        Wait-Job $job | Out-Null
        
        $result = Receive-Job $job
        $results[$jobInfo.Browser] = $result
        
        $status = if ($result.Success) { "?" } else { "?" }
        $color = if ($result.Success) { "Green" } else { "Red" }
        
        Write-Host "$status [Thread $($result.ThreadId)] $($jobInfo.Browser): $($result.Passed)/$($result.Total) passed ($($result.Duration.ToString('F2'))s)" -ForegroundColor $color
        
        $totalTests += $result.Total
        $totalPassed += $result.Passed
        $totalFailed += $result.Failed
        
        Remove-Job $job
    }
} else {
    Write-Host "Running tests in SEQUENTIAL mode..." -ForegroundColor Yellow
    Write-Host ""
    
    foreach ($browser in $browsersToTest) {
        $result = Run-BrowserTests -Browser $browser
        $results[$browser] = $result
        
        $totalTests += $result.Total
        $totalPassed += $result.Passed
        $totalFailed += $result.Failed
        
        $status = if ($result.Success) { "?" } else { "?" }
        $color = if ($result.Success) { "Green" } else { "Red" }
        
        Write-Host "$status $browser : $($result.Passed)/$($result.Total) passed ($($result.Duration.ToString('F2'))s)" -ForegroundColor $color
        Write-Host ""
    }
}

$endTime = Get-Date
$totalDuration = ($endTime - $startTime).TotalSeconds

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SUMMARY" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Execution Mode: $(if ($isParallel) { 'PARALLEL' } else { 'SEQUENTIAL' })" -ForegroundColor White
Write-Host "Total Duration: $($totalDuration.ToString('F2')) seconds" -ForegroundColor White
Write-Host "Browsers Tested: $($browsersToTest.Count)" -ForegroundColor White
Write-Host ""

foreach ($browser in $browsersToTest) {
    $result = $results[$browser]
    $status = if ($result.Success) { "?" } else { "?" }
    $color = if ($result.Success) { "Green" } else { "Red" }
    
    Write-Host "$status $browser : $($result.Passed)/$($result.Total) passed ($($result.Duration.ToString('F2'))s)" -ForegroundColor $color
}

Write-Host ""
Write-Host "Total Tests: $totalTests" -ForegroundColor White
Write-Host "Total Passed: $totalPassed" -ForegroundColor Green
Write-Host "Total Failed: $totalFailed" -ForegroundColor $(if ($totalFailed -eq 0) { "Green" } else { "Red" })

$successRate = if ($totalTests -gt 0) { [math]::Round(($totalPassed / $totalTests) * 100, 2) } else { 0 }
Write-Host "Success Rate: $successRate%" -ForegroundColor $(if ($successRate -eq 100) { "Green" } else { "Yellow" })

# Calculate speedup for parallel execution
if ($isParallel -and $browsersToTest.Count -gt 1) {
    $sequentialTime = ($results.Values | Measure-Object -Property Duration -Sum).Sum
    $speedup = if ($totalDuration -gt 0) { $sequentialTime / $totalDuration } else { 1 }
    Write-Host "Parallel Speedup: $($speedup.ToString('F2'))x faster" -ForegroundColor Magenta
}

Write-Host ""

# Generate report
if ($GenerateReport) {
    Write-Host "Generating parallel execution report..." -ForegroundColor Yellow
    
    $reportContent = @"
<!DOCTYPE html>
<html>
<head>
    <title>Parallel Test Execution Report</title>
    <style>
        body { font-family: 'Segoe UI', Arial, sans-serif; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); padding: 20px; margin: 0; }
        .container { max-width: 1400px; margin: 0 auto; background: white; border-radius: 12px; padding: 30px; box-shadow: 0 20px 60px rgba(0,0,0,0.3); }
        h1 { color: #333; text-align: center; margin-bottom: 10px; }
        .subtitle { text-align: center; color: #666; margin-bottom: 30px; }
        .mode-badge { display: inline-block; padding: 8px 16px; border-radius: 20px; font-weight: bold; font-size: 14px; margin: 0 10px; }
        .parallel { background: #28a745; color: white; }
        .sequential { background: #ffc107; color: #333; }
        .stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 20px; margin: 30px 0; }
        .stat-card { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 20px; border-radius: 8px; text-align: center; }
        .stat-number { font-size: 36px; font-weight: bold; margin: 10px 0; }
        .stat-label { font-size: 14px; opacity: 0.9; text-transform: uppercase; letter-spacing: 1px; }
        .browser-results { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 20px; margin: 20px 0; }
        .browser-card { border: 2px solid #ddd; padding: 20px; border-radius: 8px; }
        .browser-card.pass { border-color: #28a745; background: #f8fff9; }
        .browser-card.fail { border-color: #dc3545; background: #fff8f8; }
        .browser-name { font-size: 24px; font-weight: bold; margin-bottom: 10px; }
        .browser-stats { font-size: 16px; line-height: 1.8; }
        .pass-text { color: #28a745; font-weight: bold; }
        .fail-text { color: #dc3545; font-weight: bold; }
        .duration { color: #17a2b8; font-weight: bold; }
        .speedup { background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%); color: white; padding: 15px; border-radius: 8px; text-align: center; margin: 20px 0; }
        .speedup-number { font-size: 48px; font-weight: bold; }
        .timestamp { text-align: center; color: #999; font-size: 12px; margin-top: 30px; }
    </style>
</head>
<body>
    <div class="container">
        <h1>? Parallel Test Execution Report</h1>
        <div class="subtitle">
            <span class="mode-badge $(if ($isParallel) { 'parallel' } else { 'sequential' })">
                $(if ($isParallel) { 'PARALLEL' } else { 'SEQUENTIAL' }) MODE
            </span>
        </div>
        
        <div class="stats">
            <div class="stat-card">
                <div class="stat-label">Total Tests</div>
                <div class="stat-number">$totalTests</div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Passed</div>
                <div class="stat-number">$totalPassed</div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Failed</div>
                <div class="stat-number">$totalFailed</div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Duration</div>
                <div class="stat-number">$($totalDuration.ToString('F1'))s</div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Success Rate</div>
                <div class="stat-number">$successRate%</div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Browsers</div>
                <div class="stat-number">$($browsersToTest.Count)</div>
            </div>
        </div>
"@

    if ($isParallel -and $browsersToTest.Count -gt 1) {
        $sequentialTime = ($results.Values | Measure-Object -Property Duration -Sum).Sum
        $speedup = if ($totalDuration -gt 0) { $sequentialTime / $totalDuration } else { 1 }
        
        $reportContent += @"
        <div class="speedup">
            <div>Parallel Execution Speedup</div>
            <div class="speedup-number">$($speedup.ToString('F2'))x</div>
            <div>Faster than sequential execution</div>
        </div>
"@
    }

    $reportContent += @"
        <h2>Browser Results</h2>
        <div class="browser-results">
"@

    foreach ($browser in $browsersToTest) {
        $result = $results[$browser]
        $cardClass = if ($result.Success) { "pass" } else { "fail" }
        
        $reportContent += @"
            <div class="browser-card $cardClass">
                <div class="browser-name">$($result.Browser)</div>
                <div class="browser-stats">
                    <div>Total: $($result.Total)</div>
                    <div class="pass-text">Passed: $($result.Passed)</div>
                    <div class="fail-text">Failed: $($result.Failed)</div>
                    <div class="duration">Duration: $($result.Duration.ToString('F2'))s</div>
                </div>
            </div>
"@
    }

    $reportContent += @"
        </div>
        <div class="timestamp">Generated: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")</div>
    </div>
</body>
</html>
"@

    $reportPath = "bin\Debug\net9.0\parallel-execution-report.html"
    $reportContent | Out-File -FilePath $reportPath -Encoding UTF8
    
    Write-Host "Report saved to: $reportPath" -ForegroundColor Green
    Write-Host "Opening report..." -ForegroundColor Yellow
    Start-Process $reportPath
}

Write-Host ""
Write-Host "=== Parallel Test Execution Complete ===" -ForegroundColor Cyan

# Exit with error code if any tests failed
if ($totalFailed -gt 0) {
    exit 1
}
