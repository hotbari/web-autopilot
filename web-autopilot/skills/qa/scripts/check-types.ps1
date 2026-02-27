# check-types.ps1 - Check types for backend (mypy) and frontend (tsc)
# Usage: .\check-types.ps1 [-BackendOnly] [-FrontendOnly] [-Strict]

<#
.SYNOPSIS
    Check types for backend (mypy) and frontend (TypeScript).

.DESCRIPTION
    Performs type checking for Python backend using mypy and
    TypeScript frontend using tsc compiler.

.PARAMETER BackendOnly
    Check only backend types (mypy)

.PARAMETER FrontendOnly
    Check only frontend types (tsc)

.PARAMETER Strict
    Enable strict type checking mode

.EXAMPLE
    .\check-types.ps1
    .\check-types.ps1 -BackendOnly
    .\check-types.ps1 -FrontendOnly -Strict

.NOTES
    Requires mypy for backend and TypeScript for frontend
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [switch]$BackendOnly,

    [Parameter(Mandatory=$false)]
    [switch]$FrontendOnly,

    [Parameter(Mandatory=$false)]
    [switch]$Strict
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

function Write-Warning {
    param([string]$Message)
    Write-Host "⚠ $Message" -ForegroundColor Yellow
}

# Track results
$backendPassed = $false
$frontendPassed = $false
$backendErrorCount = 0
$frontendErrorCount = 0

# Check backend types with mypy
function Test-BackendTypes {
    Write-Header "BACKEND TYPE CHECKING (mypy)"

    # Find backend directory
    $backendDir = $null
    if (Test-Path "backend") {
        $backendDir = "backend"
    } elseif ((Test-Path "requirements.txt") -and (Test-Path "app")) {
        $backendDir = "."
    } elseif (Test-Path "requirements.txt") {
        $backendDir = "."
    } else {
        Write-Error "Backend directory not found"
        return $false
    }

    Write-Info "Checking types in: $backendDir"

    # Save current location
    $originalLocation = Get-Location

    try {
        # Change to backend directory
        Set-Location $backendDir

        # Check if mypy is available
        if (-not (Get-Command mypy -ErrorAction SilentlyContinue)) {
            Write-Warning "mypy is not installed"
            Write-Host "  Install with: pip install mypy"
            Set-Location $originalLocation
            return $false
        }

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

        # Find Python package directory
        $packageDir = $null
        if (Test-Path "app") {
            $packageDir = "app"
        } else {
            # Find first directory with __init__.py
            $dirs = Get-ChildItem -Directory
            foreach ($dir in $dirs) {
                if (Test-Path (Join-Path $dir.FullName "__init__.py")) {
                    $packageDir = $dir.Name
                    break
                }
            }
        }

        if (-not $packageDir) {
            Write-Warning "No Python package directory found"
            Set-Location $originalLocation
            return $false
        }

        Write-Info "Checking package: $packageDir"

        # Build mypy command
        $mypyArgs = @($packageDir)

        if ($Strict) {
            $mypyArgs += "--strict"
            Write-Info "Running in strict mode"
        }

        # Check if mypy.ini or setup.cfg exists
        if (Test-Path "mypy.ini") {
            Write-Info "Using mypy.ini configuration"
        } elseif (Test-Path "setup.cfg") {
            Write-Info "Using setup.cfg configuration"
        } elseif (Test-Path "pyproject.toml") {
            Write-Info "Using pyproject.toml configuration"
        }

        # Run mypy
        $output = & mypy @mypyArgs 2>&1 | Out-String
        $exitCode = $LASTEXITCODE

        # Display output
        if ($output) {
            Write-Host $output
        }

        # Count errors
        $script:backendErrorCount = ([regex]::Matches($output, "error:")).Count

        Set-Location $originalLocation

        if ($exitCode -eq 0) {
            Write-Success "Backend types: No errors found"
            return $true
        } else {
            Write-Error "Backend types: $backendErrorCount error(s) found"
            return $false
        }
    } catch {
        Set-Location $originalLocation
        Write-Error "Failed to check backend types: $_"
        return $false
    }
}

# Check frontend types with TypeScript compiler
function Test-FrontendTypes {
    Write-Header "FRONTEND TYPE CHECKING (tsc)"

    # Find frontend directory
    $frontendDir = $null
    if (Test-Path "frontend") {
        $frontendDir = "frontend"
    } elseif ((Test-Path "package.json") -and (Test-Path "tsconfig.json")) {
        $frontendDir = "."
    } else {
        Write-Error "Frontend directory not found"
        return $false
    }

    Write-Info "Checking types in: $frontendDir"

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
            Write-Warning "node_modules not found"
            Write-Host "  Run: npm install"
            Set-Location $originalLocation
            return $false
        }

        # Check if TypeScript is installed
        $tscPath = "node_modules\.bin\tsc.cmd"
        if (-not (Test-Path $tscPath)) {
            $tscPath = "node_modules\.bin\tsc"
            if (-not (Test-Path $tscPath)) {
                Write-Warning "TypeScript is not installed"
                Write-Host "  Install with: npm install --save-dev typescript"
                Set-Location $originalLocation
                return $false
            }
        }

        # Check if tsconfig.json exists
        if (-not (Test-Path "tsconfig.json")) {
            Write-Error "tsconfig.json not found"
            Set-Location $originalLocation
            return $false
        }

        Write-Info "Using tsconfig.json configuration"

        # Build tsc command
        $tscArgs = @("--noEmit")

        if ($Strict) {
            $tscArgs += "--strict"
            Write-Info "Running in strict mode"
        }

        # Run tsc
        $output = & npx tsc @tscArgs 2>&1 | Out-String
        $exitCode = $LASTEXITCODE

        # Display output
        if ($output) {
            Write-Host $output
        }

        # Count errors
        $script:frontendErrorCount = ([regex]::Matches($output, "error TS")).Count

        Set-Location $originalLocation

        if ($exitCode -eq 0) {
            Write-Success "Frontend types: No errors found"
            return $true
        } else {
            Write-Error "Frontend types: $frontendErrorCount error(s) found"
            return $false
        }
    } catch {
        Set-Location $originalLocation
        Write-Error "Failed to check frontend types: $_"
        return $false
    }
}

# Main execution
Write-Header "TYPE CHECKING"

$overallSuccess = $true

# Check backend types
if ($runBackend) {
    $backendPassed = Test-BackendTypes
    if (-not $backendPassed) {
        $overallSuccess = $false
    }
}

# Check frontend types
if ($runFrontend) {
    $frontendPassed = Test-FrontendTypes
    if (-not $frontendPassed) {
        $overallSuccess = $false
    }
}

# Print summary
Write-Header "TYPE CHECK SUMMARY"

if ($runBackend) {
    if ($backendPassed) {
        Write-Success "Backend: PASSED (0 errors)"
    } else {
        Write-Error "Backend: FAILED ($backendErrorCount errors)"
    }
}

if ($runFrontend) {
    if ($frontendPassed) {
        Write-Success "Frontend: PASSED (0 errors)"
    } else {
        Write-Error "Frontend: FAILED ($frontendErrorCount errors)"
    }
}

Write-Host ""

if ($overallSuccess) {
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host "  ALL TYPE CHECKS PASSED ✓" -ForegroundColor Green
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host ""
    exit 0
} else {
    Write-Host "================================================================" -ForegroundColor Red
    Write-Host "  TYPE CHECK FAILED ✗" -ForegroundColor Red
    Write-Host "================================================================" -ForegroundColor Red
    Write-Host ""

    # Show total error count
    $totalErrors = $backendErrorCount + $frontendErrorCount
    if ($totalErrors -gt 0) {
        Write-Host "Total errors: $totalErrors" -ForegroundColor Yellow
        Write-Host ""
    }

    exit 1
}
