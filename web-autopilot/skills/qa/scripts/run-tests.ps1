# run-tests.ps1 - Run all tests for backend and frontend
# Usage: .\run-tests.ps1 [-BackendOnly] [-FrontendOnly] [-VerboseOutput]

<#
.SYNOPSIS
    Run all tests for backend (pytest) and frontend (npm test).

.DESCRIPTION
    Executes test suites for both backend and frontend components.
    Can run tests selectively or all at once.

.PARAMETER BackendOnly
    Run only backend tests (pytest)

.PARAMETER FrontendOnly
    Run only frontend tests (npm test)

.PARAMETER VerboseOutput
    Show verbose test output

.EXAMPLE
    .\run-tests.ps1
    .\run-tests.ps1 -BackendOnly
    .\run-tests.ps1 -FrontendOnly -VerboseOutput

.NOTES
    Requires pytest for backend and npm for frontend
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [switch]$BackendOnly,

    [Parameter(Mandatory=$false)]
    [switch]$FrontendOnly,

    [Parameter(Mandatory=$false)]
    [switch]$VerboseOutput
)

# Enable strict mode
Set-StrictMode -Version Latest
$ErrorActionPreference = "Continue"

# Determine what to run
$runBackend = -not $FrontendOnly
$runFrontend = -not $BackendOnly

# Helper functions
function Write-Header {
    param([string]$Message)
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Blue
    Write-Host "  $Message" -ForegroundColor Blue
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Blue
    Write-Host ""
}

function Write-Success {
    param([string]$Message)
    Write-Host "✓ $Message" -ForegroundColor Green
}

function Write-Error {
    param([string]$Message)
    Write-Host "✗ $Message" -ForegroundColor Red
}

function Write-Info {
    param([string]$Message)
    Write-Host "→ $Message" -ForegroundColor Yellow
}

# Track results
$backendPassed = $false
$frontendPassed = $false

# Run backend tests
function Invoke-BackendTests {
    Write-Header "BACKEND TESTS (pytest)"

    # Find backend directory
    $backendDir = $null
    if (Test-Path "backend") {
        $backendDir = "backend"
    } elseif ((Test-Path "requirements.txt") -and (Test-Path "pytest.ini")) {
        $backendDir = "."
    } else {
        Write-Error "Backend directory not found"
        return $false
    }

    Write-Info "Running tests in: $backendDir"

    # Check if pytest is available
    if (-not (Get-Command pytest -ErrorAction SilentlyContinue)) {
        Write-Error "pytest is not installed"
        Write-Host "  Install with: pip install pytest"
        return $false
    }

    # Save current location
    $originalLocation = Get-Location

    try {
        # Change to backend directory
        Set-Location $backendDir

        # Check if virtual environment exists
        $venvDir = $null
        if (Test-Path "venv") {
            $venvDir = "venv"
        } elseif (Test-Path ".venv") {
            $venvDir = ".venv"
        }

        if ($venvDir) {
            Write-Info "Activating virtual environment: $venvDir"
            $activateScript = Join-Path $venvDir "Scripts\Activate.ps1"
            if (Test-Path $activateScript) {
                & $activateScript
            }
        }

        # Run pytest
        if ($VerboseOutput) {
            pytest -v --tb=short --color=yes
        } else {
            pytest --tb=short --color=yes
        }

        $exitCode = $LASTEXITCODE

        Set-Location $originalLocation

        if ($exitCode -eq 0) {
            Write-Success "Backend tests passed"
            return $true
        } else {
            Write-Error "Backend tests failed"
            return $false
        }
    } catch {
        Set-Location $originalLocation
        Write-Error "Failed to run backend tests: $_"
        return $false
    }
}

# Run frontend tests
function Invoke-FrontendTests {
    Write-Header "FRONTEND TESTS (npm test)"

    # Find frontend directory
    $frontendDir = $null
    if (Test-Path "frontend") {
        $frontendDir = "frontend"
    } elseif ((Test-Path "package.json") -and (Test-Path "src")) {
        $frontendDir = "."
    } else {
        Write-Error "Frontend directory not found"
        return $false
    }

    Write-Info "Running tests in: $frontendDir"

    # Check if npm is available
    if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
        Write-Error "npm is not installed"
        return $false
    }

    # Save current location
    $originalLocation = Get-Location

    try {
        # Change to frontend directory
        Set-Location $frontendDir

        # Check if node_modules exists
        if (-not (Test-Path "node_modules")) {
            Write-Error "node_modules not found"
            Write-Host "  Run: npm install"
            Set-Location $originalLocation
            return $false
        }

        # Check if test script exists
        $packageJson = Get-Content "package.json" -Raw | ConvertFrom-Json
        if (-not $packageJson.scripts.test) {
            Write-Error "No test script found in package.json"
            Set-Location $originalLocation
            return $false
        }

        # Run npm test
        if ($VerboseOutput) {
            npm test -- --passWithNoTests --watchAll=false
        } else {
            npm test -- --passWithNoTests --watchAll=false 2>&1 | Out-Host
        }

        $exitCode = $LASTEXITCODE

        Set-Location $originalLocation

        if ($exitCode -eq 0) {
            Write-Success "Frontend tests passed"
            return $true
        } else {
            Write-Error "Frontend tests failed"
            return $false
        }
    } catch {
        Set-Location $originalLocation
        Write-Error "Failed to run frontend tests: $_"
        return $false
    }
}

# Main execution
Write-Header "RUNNING ALL TESTS"

$overallSuccess = $true

# Run backend tests
if ($runBackend) {
    $backendPassed = Invoke-BackendTests
    if (-not $backendPassed) {
        $overallSuccess = $false
    }
}

# Run frontend tests
if ($runFrontend) {
    $frontendPassed = Invoke-FrontendTests
    if (-not $frontendPassed) {
        $overallSuccess = $false
    }
}

# Print summary
Write-Header "TEST SUMMARY"

if ($runBackend) {
    if ($backendPassed) {
        Write-Success "Backend: PASSED"
    } else {
        Write-Error "Backend: FAILED"
    }
}

if ($runFrontend) {
    if ($frontendPassed) {
        Write-Success "Frontend: PASSED"
    } else {
        Write-Error "Frontend: FAILED"
    }
}

Write-Host ""

if ($overallSuccess) {
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host "  ALL TESTS PASSED ✓" -ForegroundColor Green
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host ""
    exit 0
} else {
    Write-Host "================================================================" -ForegroundColor Red
    Write-Host "  SOME TESTS FAILED ✗" -ForegroundColor Red
    Write-Host "================================================================" -ForegroundColor Red
    Write-Host ""
    exit 1
}
