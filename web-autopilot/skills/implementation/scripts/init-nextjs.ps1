# init-nextjs.ps1 - Initialize Next.js project with TypeScript, Tailwind CSS, and App Router
# Usage: .\init-nextjs.ps1 -ProjectName <name> [-TargetDirectory <path>]

<#
.SYNOPSIS
    Initialize a Next.js project with TypeScript, Tailwind CSS, and App Router.

.DESCRIPTION
    Creates a new Next.js project with pre-configured setup including:
    - TypeScript and Tailwind CSS
    - App Router architecture
    - Additional utilities (axios, zod, react-hook-form)
    - Standard project structure
    - API client configuration
    - Validation schemas

.PARAMETER ProjectName
    Name of the project (lowercase letters, numbers, and hyphens only)

.PARAMETER TargetDirectory
    Target directory for project creation (defaults to current directory)

.EXAMPLE
    .\init-nextjs.ps1 -ProjectName my-app
    .\init-nextjs.ps1 -ProjectName my-app -TargetDirectory C:\Projects

.NOTES
    Requires Node.js and npm to be installed
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [string]$ProjectName,

    [Parameter(Mandatory=$false)]
    [string]$TargetDirectory = "."
)

# Enable strict mode
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Helper functions
function Write-Success {
    param([string]$Message)
    Write-Host "✓ $Message" -ForegroundColor Green
}

function Write-Info {
    param([string]$Message)
    Write-Host "→ $Message" -ForegroundColor Yellow
}

function Write-ErrorMessage {
    param([string]$Message)
    Write-Host "Error: $Message" -ForegroundColor Red
}

function Exit-WithError {
    param([string]$Message)
    Write-ErrorMessage $Message
    exit 1
}

# Validate project name
if ($ProjectName -notmatch '^[a-z0-9-]+$') {
    Exit-WithError "Project name must contain only lowercase letters, numbers, and hyphens"
}

# Create target directory if needed
if ($TargetDirectory -ne "." -and -not (Test-Path $TargetDirectory)) {
    Write-Info "Creating target directory: $TargetDirectory"
    try {
        New-Item -ItemType Directory -Path $TargetDirectory -Force | Out-Null
    } catch {
        Exit-WithError "Failed to create target directory: $_"
    }
}

# Change to target directory
try {
    Set-Location $TargetDirectory
} catch {
    Exit-WithError "Failed to change to target directory: $_"
}

# Check if project already exists
if (Test-Path $ProjectName) {
    Exit-WithError "Project directory '$ProjectName' already exists"
}

# Check for required commands
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Exit-WithError "Node.js is not installed"
}

if (-not (Get-Command npx -ErrorAction SilentlyContinue)) {
    Exit-WithError "npx is not installed"
}

Write-Info "Initializing Next.js project: $ProjectName"

# Create Next.js project with TypeScript and Tailwind CSS
try {
    npx create-next-app@latest $ProjectName `
        --typescript `
        --tailwind `
        --app `
        --src-dir `
        --import-alias "@/*" `
        --use-npm `
        --no-git

    if ($LASTEXITCODE -ne 0) {
        throw "create-next-app failed"
    }
} catch {
    Exit-WithError "Failed to create Next.js project: $_"
}

Write-Success "Next.js project created"

# Change to project directory
try {
    Set-Location $ProjectName
} catch {
    Exit-WithError "Failed to enter project directory: $_"
}

# Install additional base dependencies
Write-Info "Installing additional dependencies..."
try {
    npm install --save axios zod react-hook-form '@hookform/resolvers'
    if ($LASTEXITCODE -ne 0) {
        throw "npm install failed"
    }
} catch {
    Exit-WithError "Failed to install dependencies: $_"
}

try {
    npm install --save-dev '@types/node' '@types/react' '@types/react-dom'
    if ($LASTEXITCODE -ne 0) {
        throw "npm install dev dependencies failed"
    }
} catch {
    Exit-WithError "Failed to install dev dependencies: $_"
}

Write-Success "Dependencies installed"

# Create additional folder structure
Write-Info "Setting up project structure..."

$directories = @(
    "src\components",
    "src\lib",
    "src\hooks",
    "src\types",
    "src\utils",
    "src\components\ui",
    "src\components\forms",
    "src\components\layout",
    "src\lib\api",
    "src\lib\validation"
)

foreach ($dir in $directories) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
}

Write-Success "Folder structure created"

# Create basic utility files
Write-Info "Creating utility files..."

# API client
$apiClientContent = @'
import axios from 'axios';

const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000/api';

export const apiClient = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor for adding auth token
apiClient.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('auth_token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => Promise.reject(error)
);

// Response interceptor for handling errors
apiClient.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Handle unauthorized access
      localStorage.removeItem('auth_token');
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);
'@

Set-Content -Path "src\lib\api\client.ts" -Value $apiClientContent

# Type definitions
$typesContent = @'
// Global type definitions
export interface ApiError {
  message: string;
  code?: string;
  details?: Record<string, any>;
}

export interface ApiResponse<T> {
  data: T;
  message?: string;
}

export interface PaginatedResponse<T> {
  items: T[];
  total: number;
  page: number;
  pageSize: number;
  totalPages: number;
}
'@

Set-Content -Path "src\types\index.ts" -Value $typesContent

# Validation schemas
$schemasContent = @'
import { z } from 'zod';

// Example validation schemas
export const emailSchema = z.string().email('Invalid email address');

export const passwordSchema = z
  .string()
  .min(8, 'Password must be at least 8 characters')
  .regex(/[A-Z]/, 'Password must contain at least one uppercase letter')
  .regex(/[a-z]/, 'Password must contain at least one lowercase letter')
  .regex(/[0-9]/, 'Password must contain at least one number');

export const loginSchema = z.object({
  email: emailSchema,
  password: z.string().min(1, 'Password is required'),
});

export type LoginFormData = z.infer<typeof loginSchema>;
'@

Set-Content -Path "src\lib\validation\schemas.ts" -Value $schemasContent

# CN utility
$cnContent = @'
import { type ClassValue, clsx } from 'clsx';
import { twMerge } from 'tailwind-merge';

/**
 * Merge Tailwind CSS classes with conflict resolution
 */
export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}
'@

Set-Content -Path "src\utils\cn.ts" -Value $cnContent

# Install clsx and tailwind-merge for cn utility
try {
    npm install --save clsx tailwind-merge
    if ($LASTEXITCODE -ne 0) {
        throw "npm install utility dependencies failed"
    }
} catch {
    Exit-WithError "Failed to install utility dependencies: $_"
}

Write-Success "Utility files created"

# Create .env.local template
$envContent = @'
# API Configuration
NEXT_PUBLIC_API_URL=http://localhost:8000/api

# Add other environment variables here
'@

Set-Content -Path ".env.local.example" -Value $envContent

# Create .gitignore if not exists
if (-not (Test-Path ".gitignore")) {
    $gitignoreContent = @'
# Dependencies
node_modules
.pnp
.pnp.js

# Testing
coverage

# Next.js
.next
out
build

# Production
dist

# Misc
.DS_Store
*.pem

# Debug
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Local env files
.env.local
.env.development.local
.env.test.local
.env.production.local

# Vercel
.vercel

# TypeScript
*.tsbuildinfo
next-env.d.ts
'@

    Set-Content -Path ".gitignore" -Value $gitignoreContent
}

Write-Success "Configuration files created"

# Create README
$readmeContent = @"
# $ProjectName

Next.js project with TypeScript, Tailwind CSS, and App Router.

## Getting Started

1. Install dependencies:
   ``````bash
   npm install
   ``````

2. Copy ``.env.local.example`` to ``.env.local`` and configure:
   ``````bash
   copy .env.local.example .env.local
   ``````

3. Run the development server:
   ``````bash
   npm run dev
   ``````

4. Open [http://localhost:3000](http://localhost:3000) in your browser.

## Project Structure

- ``src/app/`` - Next.js App Router pages and layouts
- ``src/components/`` - React components
  - ``ui/`` - Reusable UI components
  - ``forms/`` - Form components
  - ``layout/`` - Layout components
- ``src/lib/`` - Utility libraries
  - ``api/`` - API client configuration
  - ``validation/`` - Zod validation schemas
- ``src/hooks/`` - Custom React hooks
- ``src/types/`` - TypeScript type definitions
- ``src/utils/`` - Utility functions

## Available Scripts

- ``npm run dev`` - Start development server
- ``npm run build`` - Build for production
- ``npm start`` - Start production server
- ``npm run lint`` - Run ESLint

## Dependencies

- **Next.js** - React framework with App Router
- **TypeScript** - Static type checking
- **Tailwind CSS** - Utility-first CSS framework
- **Axios** - HTTP client
- **Zod** - Schema validation
- **React Hook Form** - Form management

Created with init-nextjs.ps1
"@

Set-Content -Path "README.md" -Value $readmeContent

Write-Success "README created"

# Print completion message
Write-Host ""
Write-Host "================================================================" -ForegroundColor Green
Write-Host "  Next.js project initialized successfully!" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Green
Write-Host ""
Write-Host "Project: " -NoNewline
Write-Host $ProjectName -ForegroundColor Yellow
Write-Host "Location: " -NoNewline
Write-Host (Get-Location).Path -ForegroundColor Yellow
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. cd $ProjectName"
Write-Host "  2. copy .env.local.example .env.local"
Write-Host "  3. npm run dev"
Write-Host ""
