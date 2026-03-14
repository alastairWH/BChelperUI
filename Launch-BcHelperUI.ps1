#requires -Version 5.1

<#
.SYNOPSIS
    Launcher script for the BC Container Helper UI
.DESCRIPTION
    Simple script to start the BC Container Helper UI application
.USAGE
    .\Launch-BcHelperUI.ps1
    
    NOTE: This script must be run as Administrator. 
    Right-click on Run-BcHelperUI.bat and select "Run as Administrator" to launch.
#>

# Default module path
$ModulePath = "C:\Users\Alastair\Documents\PowerShell\Modules\BcContainerHelper\6.1.11"

# Check if running as Administrator
$isAdmin = ([System.Security.Principal.WindowsPrincipal][System.Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "WARNING: This script is not running as Administrator" -ForegroundColor Yellow
    Write-Host "Some operations may fail. Consider running as Administrator." -ForegroundColor Yellow
    Write-Host "Right-click on Run-BcHelperUI.bat and select 'Run as Administrator'" -ForegroundColor Yellow
    Write-Host ""
}

# Check if module exists
if (-not (Test-Path $ModulePath)) {
    Write-Host "ERROR: BcContainerHelper module not found at: $ModulePath" -ForegroundColor Red
    Write-Host "Please adjust the module path in this script." -ForegroundColor Yellow
    exit 1
}

Write-Host "Launching BC Container Helper UI..." -ForegroundColor Green

# Get the script directory - use $PSScriptRoot for reliability
$scriptDir = $PSScriptRoot
if ([string]::IsNullOrEmpty($scriptDir)) {
    $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
}
if ([string]::IsNullOrEmpty($scriptDir)) {
    Write-Host "ERROR: Unable to determine script directory" -ForegroundColor Red
    exit 1
}

Write-Host "Script directory: $scriptDir" -ForegroundColor Cyan

# Launch the main UI script
$uiScript = Join-Path $scriptDir "BcHelperUI.ps1"

if (-not (Test-Path $uiScript)) {
    Write-Host "ERROR: BcHelperUI.ps1 not found at: $uiScript" -ForegroundColor Red
    exit 1
}

& $uiScript -ModulePath $ModulePath
