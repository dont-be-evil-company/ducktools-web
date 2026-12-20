#Requires -Version 5.1

<#
.SYNOPSIS
    ducktools Installation Script for Windows

.DESCRIPTION
    Downloads the latest full ducktools release archive from GitHub and installs
    ducktools, duckfmt, ducklint, and duckpkg.
#>

param(
    [switch]$SystemWide
)

$ErrorActionPreference = "Stop"

$Repo = "dont-be-evil-company/ducktools"
$Marker = "https://ducktools.dev"
$Binaries = @("ducktools.exe", "duckfmt.exe", "ducklint.exe", "duckpkg.exe")

if ($PSVersionTable.PSVersion.Major -lt 6) {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
}

function Write-Status {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Blue
}

function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor Green
}

function Write-WarningMsg {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor Yellow
}

function Write-ErrorMsg {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Get-WindowsArchitecture {
    $arch = $env:PROCESSOR_ARCHITECTURE
    if ($env:PROCESSOR_ARCHITEW6432) {
        $arch = $env:PROCESSOR_ARCHITEW6432
    }
    switch ($arch) {
        "AMD64" { return "amd64" }
        "ARM64" { return "arm64" }
        default {
            Write-ErrorMsg "Unsupported architecture: $arch"
            exit 1
        }
    }
}

function Get-LatestVersion {
    try {
        $headers = @{
            "User-Agent" = "ducktools-install"
            "Accept"     = "application/vnd.github+json"
        }
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" -Headers $headers
        if (-not $release.tag_name) {
            throw "GitHub response did not include a release tag"
        }
        return $release.tag_name
    } catch {
        Write-ErrorMsg "Failed to get latest version from GitHub: $($_.Exception.Message)"
        exit 1
    }
}

function Test-DucktoolsBinary {
    param([string]$Path)
    if (-not (Test-Path $Path)) {
        return $false
    }
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $text = [System.Text.Encoding]::ASCII.GetString($bytes)
    return $text.Contains($Marker)
}

function Get-InstallDirectory {
    if ($SystemWide) {
        if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
            Write-ErrorMsg "System-wide installation requires Administrator privileges."
            exit 1
        }
        return "C:\Program Files\ducktools"
    }

    $installDir = Join-Path $env:LOCALAPPDATA "ducktools"
    if (-not (Test-Path $installDir)) {
        New-Item -ItemType Directory -Path $installDir -Force | Out-Null
    }
    return $installDir
}

function Add-ToPath {
    param([string]$InstallDir)

    $scope = if ($SystemWide) { "Machine" } else { "User" }
    $currentPath = [Environment]::GetEnvironmentVariable("PATH", $scope)
    if ($currentPath -notlike "*$InstallDir*") {
        $newPath = if ($currentPath) { "$currentPath;$InstallDir" } else { $InstallDir }
        [Environment]::SetEnvironmentVariable("PATH", $newPath, $scope)
        Write-Status "Added $InstallDir to $scope PATH"
        Write-WarningMsg "You may need to restart your terminal for PATH changes to take effect"
    }
}

function Install-Binary {
    param(
        [string]$SourcePath,
        [string]$InstallPath,
        [string]$Label
    )

    if (Test-Path $InstallPath) {
        if (-not (Test-DucktoolsBinary -Path $InstallPath)) {
            if ($Label -eq "ducktools.exe") {
                Write-ErrorMsg "Refusing to overwrite ${InstallPath}: existing file is not a Ducktools binary"
                exit 1
            }
            Write-WarningMsg "Skipping ${InstallPath}: existing file is not a Ducktools binary"
            return
        }
        $backupPath = "$InstallPath.backup.$(Get-Date -Format 'yyyyMMdd_HHmmss')"
        Write-WarningMsg "Backing up existing binary to $backupPath"
        Copy-Item $InstallPath $backupPath
    }

    Write-Status "Installing $Label to $InstallPath..."
    Copy-Item $SourcePath $InstallPath -Force
    Write-Success "$Label installed successfully to $InstallPath"
}

function Main {
    Write-Status "Installing ducktools..."

    $architecture = Get-WindowsArchitecture
    Write-Status "Detected architecture: $architecture"

    $version = Get-LatestVersion
    Write-Status "Latest version: $version"

    $bare = $version.TrimStart("v")
    $archiveName = "ducktools_${bare}_windows_${architecture}.zip"
    $downloadUrl = "https://github.com/$Repo/releases/download/$version/$archiveName"

    $tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("ducktools-install-" + [guid]::NewGuid().ToString())
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
    $archivePath = Join-Path $tempDir $archiveName

    try {
        Write-Status "Downloading $downloadUrl"
        Invoke-WebRequest -Uri $downloadUrl -OutFile $archivePath -UseBasicParsing
        Expand-Archive -Path $archivePath -DestinationPath $tempDir -Force
    } catch {
        Write-ErrorMsg "Failed to download or extract $downloadUrl"
        Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        exit 1
    }

    $installDir = Get-InstallDirectory
    foreach ($name in $Binaries) {
        $source = Join-Path $tempDir $name
        if (-not (Test-Path $source)) {
            Write-ErrorMsg "Archive is missing $name"
            Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue
            exit 1
        }
        Install-Binary -SourcePath $source -InstallPath (Join-Path $installDir $name) -Label $name
    }

    Add-ToPath -InstallDir $installDir
    Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue

    Write-Success "ducktools installation completed successfully!"
    Write-Status "You can now run: ducktools version"
}

if ($env:OS -ne "Windows_NT") {
    Write-ErrorMsg "This script is designed for Windows systems only."
    Write-ErrorMsg "For Unix-like systems, use: curl -sSL https://ducktools.dev/install.sh | sh"
    exit 1
}

Main
