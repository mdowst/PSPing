$Parent = $PSScriptRoot
while ( -not (Test-Path (Join-Path $Parent 'src'))) {
    $Parent = Split-Path $Parent -Parent
}

$TestPath = Join-Path $Parent 'tests'
$binPath = Join-Path $Parent 'bin'
if(-not (Test-Path $binPath)){
   New-Item -ItemType Directory -Force -Path $binPath | Out-Null
}

# Set test parameters for all tests
$config = New-PesterConfiguration
$config.Output.Verbosity = 'Detailed'
$config.Run.Throw = $false
$config.TestResult.Enabled = $true
$config.TestResult.OutputFormat = 'JUnitXml'

# Run Script Analyzer Tests
$config.Run.Path = (Join-Path $TestPath 'ScriptAnalyzer')
$config.TestResult.OutputPath   = (Join-Path $binPath 'ScriptAnalyzer.TestResults.xml')
Invoke-Pester -Configuration $config

# Run Unit Tests
$config.Run.Path = (Join-Path $TestPath 'UnitTest')
$config.TestResult.OutputPath   = (Join-Path $binPath 'Pester.TestResults.xml')
Invoke-Pester -Configuration $config
