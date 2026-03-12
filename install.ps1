#!/usr/bin/env pwsh
# OpenClaw Windows Wizard - One-Click Installer
# 🚀 Get OpenClaw AI Assistant running on Windows 11 in 15 minutes!

param(
    [switch]$Verbose,
    [switch]$DryRun,
    [switch]$SkipFeishu,
    [switch]$SkipMorningGreeting,
    [string]$LogLevel = "info"
)

# ============================================================================
# CONFIGURATION
# ============================================================================

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# Colors for better UX
$Colors = @{
    Success = "Green"
    Error = "Red"
    Warning = "Yellow"
    Info = "Cyan"
    Debug = "Gray"
    Header = "Magenta"
}

# Installation paths
$Paths = @{
    OpenClaw = "$env:USERPROFILE\.openclaw"
    Workspace = "$env:USERPROFILE\.openclaw\workspace"
    Scripts = "$env:USERPROFILE\.openclaw\scripts"
    Logs = "$env:USERPROFILE\.openclaw\logs"
}

# ============================================================================
# LOGGING FUNCTIONS
# ============================================================================

function Write-Log {
    param(
        [string]$Message,
        [string]$Level = "INFO",
        [string]$Color
    )
    
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $FormattedMessage = "[$Timestamp] [$Level] $Message"
    
    if ($Color) {
        Write-Host $FormattedMessage -ForegroundColor $Color
    } else {
        switch ($Level) {
            "SUCCESS" { Write-Host $FormattedMessage -ForegroundColor $Colors.Success }
            "ERROR" { Write-Host $FormattedMessage -ForegroundColor $Colors.Error }
            "WARNING" { Write-Host $FormattedMessage -ForegroundColor $Colors.Warning }
            "DEBUG" { Write-Host $FormattedMessage -ForegroundColor $Colors.Debug }
            default { Write-Host $FormattedMessage -ForegroundColor $Colors.Info }
        }
    }
    
    # Also write to log file
    $FormattedMessage | Out-File -FilePath "$($Paths.Logs)\install.log" -Append
}

function Show-Header {
    Clear-Host
    Write-Host "`n" -NoNewline
    Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor $Colors.Header
    Write-Host "║                                                              ║" -ForegroundColor $Colors.Header
    Write-Host "║    🚀 OpenClaw Windows Wizard - One-Click Installer          ║" -ForegroundColor $Colors.Header
    Write-Host "║                                                              ║" -ForegroundColor $Colors.Header
    Write-Host "║    Get your AI assistant running in 15 minutes!              ║" -ForegroundColor $Colors.Header
    Write-Host "║                                                              ║" -ForegroundColor $Colors.Header
    Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor $Colors.Header
    Write-Host "`n"
}

# ============================================================================
# SYSTEM CHECKS
# ============================================================================

function Test-SystemRequirements {
    Write-Log "Checking system requirements..." "INFO"
    
    $Requirements = @{
        "Windows Version" = @{
            Check = { [System.Environment]::OSVersion.Version -ge [Version]"10.0.22000" }
            Message = "Windows 11 (build 22000+) required"
        }
        "PowerShell Version" = @{
            Check = { $PSVersionTable.PSVersion -ge [Version]"7.0" }
            Message = "PowerShell 7.0+ required"
        }
        "Administrator Rights" = @{
            Check = { [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) }
            Message = "Administrator rights required"
        }
        "Internet Connection" = @{
            Check = { Test-NetConnection -ComputerName "github.com" -Port 443 -InformationLevel Quiet }
            Message = "Internet connection required"
        }
        "Disk Space" = @{
            Check = { (Get-PSDrive -Name $env:SystemDrive).Free -gt 2GB }
            Message = "At least 2GB free disk space required"
        }
    }
    
    $AllPassed = $true
    foreach ($req in $Requirements.Keys) {
        try {
            if (& $Requirements[$req].Check) {
                Write-Log "✅ $req" "SUCCESS"
            } else {
                Write-Log "❌ $req: $($Requirements[$req].Message)" "ERROR"
                $AllPassed = $false
            }
        } catch {
            Write-Log "❌ $req: Check failed - $_" "ERROR"
            $AllPassed = $false
        }
    }
    
    return $AllPassed
}

function Set-ExecutionPolicy {
    Write-Log "Setting PowerShell execution policy..." "INFO"
    
    try {
        $currentPolicy = Get-ExecutionPolicy -Scope CurrentUser
        if ($currentPolicy -eq "Restricted") {
            Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
            Write-Log "✅ Execution policy set to RemoteSigned" "SUCCESS"
        } else {
            Write-Log "✅ Execution policy already set ($currentPolicy)" "SUCCESS"
        }
    } catch {
        Write-Log "⚠️  Could not set execution policy: $_" "WARNING"
    }
}

# ============================================================================
# INSTALLATION STEPS
# ============================================================================

function Install-OpenClaw {
    Write-Log "Installing OpenClaw..." "INFO"
    
    if ($DryRun) {
        Write-Log "📋 Dry run: Would install OpenClaw via npm" "DEBUG"
        return $true
    }
    
    try {
        # Check if Node.js is installed
        $nodeVersion = node --version 2>$null
        if (-not $nodeVersion) {
            Write-Log "Installing Node.js..." "INFO"
            
            # Download and install Node.js
            $nodeInstaller = "$env:TEMP\node-installer.msi"
            Invoke-WebRequest -Uri "https://nodejs.org/dist/v18.18.0/node-v18.18.0-x64.msi" -OutFile $nodeInstaller
            Start-Process msiexec.exe -Wait -ArgumentList "/i `"$nodeInstaller`" /quiet /norestart"
            Remove-Item $nodeInstaller -Force
            
            # Refresh PATH
            $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
        }
        
        # Install OpenClaw
        Write-Log "Installing OpenClaw via npm..." "INFO"
        npm install -g openclaw@latest
        
        Write-Log "✅ OpenClaw installed successfully" "SUCCESS"
        return $true
        
    } catch {
        Write-Log "❌ OpenClaw installation failed: $_" "ERROR"
        return $false
    }
}

function Setup-Workspace {
    Write-Log "Setting up workspace..." "INFO"
    
    if ($DryRun) {
        Write-Log "📋 Dry run: Would create workspace directories" "DEBUG"
        return $true
    }
    
    try {
        # Create directories
        foreach ($path in $Paths.Values) {
            if (-not (Test-Path $path)) {
                New-Item -ItemType Directory -Path $path -Force | Out-Null
                Write-Log "Created directory: $path" "DEBUG"
            }
        }
        
        # Copy configuration files
        $configFiles = @{
            "AGENTS.md" = "# AGENTS.md - Your Workspace`n`nWelcome to OpenClaw! This is your personal workspace."
            "SOUL.md" = "# SOUL.md - Your Assistant's Personality`n`nCustomize your assistant's behavior here."
            "USER.md" = "# USER.md - About You`n`nTell your assistant about yourself."
        }
        
        foreach ($file in $configFiles.Keys) {
            $filePath = Join-Path $Paths.Workspace $file
            if (-not (Test-Path $filePath)) {
                $configFiles[$file] | Out-File -FilePath $filePath -Encoding UTF8
                Write-Log "Created config file: $file" "DEBUG"
            }
        }
        
        # Copy scripts from current directory to workspace
        $scriptDir = Split-Path $MyInvocation.MyCommand.Path -Parent
        $scriptFiles = Get-ChildItem -Path $scriptDir -Filter "*.ps1" -File
        
        foreach ($script in $scriptFiles) {
            $destPath = Join-Path $Paths.Scripts $script.Name
            Copy-Item -Path $script.FullName -Destination $destPath -Force
            Write-Log "Copied script: $($script.Name)" "DEBUG"
        }
        
        Write-Log "✅ Workspace setup complete" "SUCCESS"
        return $true
        
    } catch {
        Write-Log "❌ Workspace setup failed: $_" "ERROR"
        return $false
    }
}

function Install-Skills {
    Write-Log "Installing core skills..." "INFO"
    
    if ($DryRun) {
        Write-Log "📋 Dry run: Would install 18 core skills" "DEBUG"
        return $true
    }
    
    try {
        # Run the skills installation script
        $skillsScript = Join-Path $Paths.Scripts "install-skills.ps1"
        if (Test-Path $skillsScript) {
            & $skillsScript
            Write-Log "✅ Core skills installed" "SUCCESS"
            return $true
        } else {
            Write-Log "⚠️  Skills script not found, skipping" "WARNING"
            return $true
        }
        
    } catch {
        Write-Log "❌ Skills installation failed: $_" "ERROR"
        return $false
    }
}

function Configure-Feishu {
    param([switch]$Skip)
    
    if ($Skip -or $SkipFeishu) {
        Write-Log "Skipping Feishu configuration as requested" "INFO"
        return $true
    }
    
    Write-Log "Configuring Feishu integration..." "INFO"
    
    if ($DryRun) {
        Write-Log "📋 Dry run: Would configure Feishu integration" "DEBUG"
        return $true
    }
    
    try {
        # Copy Feishu configuration template
        $templateFile = Join-Path (Split-Path $MyInvocation.MyCommand.Path -Parent) "openclaw-config-template.json"
        $configFile = Join-Path $Paths.OpenClaw "config.json"
        
        if (Test-Path $templateFile) {
            Copy-Item -Path $templateFile -Destination $configFile -Force
            
            Write-Host "`n🔧 Feishu Configuration Required" -ForegroundColor $Colors.Info
            Write-Host "=" * 50 -ForegroundColor $Colors.Info
            Write-Host "To complete Feishu integration:" -ForegroundColor $Colors.Info
            Write-Host "1. Visit: https://open.feishu.cn/app" -ForegroundColor $Colors.Info
            Write-Host "2. Create a new app" -ForegroundColor $Colors.Info
            Write-Host "3. Get App ID and App Secret" -ForegroundColor $Colors.Info
            Write-Host "4. Update $configFile with your credentials" -ForegroundColor $Colors.Info
            Write-Host "=" * 50 -ForegroundColor $Colors.Info
            Write-Host "`n"
            
            Write-Log "✅ Feishu template configured" "SUCCESS"
            return $true
        } else {
            Write-Log "⚠️  Feishu template not found" "WARNING"
            return $true
        }
        
    } catch {
        Write-Log "❌ Feishu configuration failed: $_" "ERROR"
        return $false
    }
}

function Setup-MorningGreeting {
    param([switch]$Skip)
    
    if ($Skip -or $SkipMorningGreeting) {
        Write-Log "Skipping morning greeting setup as requested" "INFO"
        return $true
    }
    
    Write-Log "Setting up morning greeting system..." "INFO"
    
    if ($DryRun) {
        Write-Log "📋 Dry run: Would setup morning greeting task" "DEBUG"
        return $true
    }
    
    try {
        # Create scheduled task for morning greetings
        $taskName = "OpenClaw Morning Greeting"
        $scriptPath = Join-Path $Paths.Scripts "morning-greeting.ps1"
        
        if (Test-Path $scriptPath) {
            $action = New-ScheduledTaskAction -Execute "pwsh.exe" -Argument "-File `"$scriptPath`""
            $trigger = New-ScheduledTaskTrigger -Daily -At "7:00AM"
            $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
            $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
            
            Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force
            
            Write-Log "✅ Morning greeting task scheduled (7:00 AM daily)" "SUCCESS"
            return $true
        } else {
            Write-Log "⚠️  Morning greeting script not found" "WARNING"
            return $true
        }
        
    } catch {
        Write-Log "❌ Morning greeting setup failed: $_" "ERROR"
        return $false
    }
}

function Verify-Installation {
    Write-Log "Verifying installation..." "INFO"
    
    if ($DryRun) {
        Write-Log "📋 Dry run: Would verify installation" "DEBUG"
        return $true
    }
    
    try {
        # Run verification script
        $verifyScript = Join-Path $Paths.Scripts "verify-installation.ps1"
        if (Test-Path $verifyScript) {
            & $verifyScript
            return $true
        } else {
            Write-Log "⚠️  Verification script not found" "WARNING"
            
            # Basic verification
            $checks = @(
                @{ Name = "OpenClaw CLI"; Check = { openclaw --version 2>$null } },
                @{ Name = "Workspace Directory"; Check = { Test-Path $Paths.Workspace } },
                @{ Name = "Configuration Files"; Check = { Test-Path (Join-Path $Paths.Workspace "AGENTS.md") } }
            )
            
            $passed = 0
            foreach ($check in $checks) {
                if (& $check.Check) {
                    Write-Log "✅ $($check.Name)" "SUCCESS"
                    $passed++
                } else {
                    Write-Log "❌ $($check.Name)" "ERROR"
                }
            }
            
            return ($passed -eq $checks.Count)
        }
        
    } catch {
        Write-Log "❌ Verification failed: $_" "ERROR"
        return $false
    }
}

# ============================================================================
# MAIN INSTALLATION FLOW
# ============================================================================

function Start-Installation {
    Show-Header
    
    Write-Log "Starting OpenClaw Windows Wizard installation..." "INFO"
    Write-Log "Mode: $(if ($DryRun) { 'Dry Run' } else { 'Live Installation' })" "INFO"
    Write-Log "Log Level: $LogLevel" "INFO"
    Write-Log "Skip Feishu: $SkipFeishu" "INFO"
    Write-Log "Skip Morning Greeting: $SkipMorningGreeting" "INFO"
    
    # Create log directory
    New-Item -ItemType Directory -Path $Paths.Logs -Force | Out-Null
    
    # Check requirements
    Write-Host "`n🔍 System Requirements Check" -ForegroundColor $Colors.Info
    Write-Host "=" * 50 -ForegroundColor $Colors.Info
    
    if (-not (Test-SystemRequirements)) {
        Write-Log "System requirements check failed. Installation cannot continue." "ERROR"
        return $false
    }
    
    # Set execution policy
    Set-ExecutionPolicy
    
    # Installation steps
    $steps = @(
        @{ Name = "Install OpenClaw"; Function = { Install-OpenClaw } },
        @{ Name = "Setup Workspace"; Function = { Setup-Workspace } },
        @{ Name = "Install Core Skills"; Function = { Install-Skills } },
        @{ Name = "Configure Feishu"; Function = { Configure-Feishu } },
        @{ Name = "Setup Morning Greeting"; Function = { Setup-MorningGreeting } },
        @{ Name = "Verify Installation"; Function = { Verify-Installation } }
    )
    
    Write-Host "`n🚀 Starting Installation" -ForegroundColor $Colors.Info
    Write-Host "=" * 50 -ForegroundColor $Colors.Info
    
    $success = $true
    foreach ($step in $steps) {
        Write-Host "`n▶️  $($step.Name)..." -ForegroundColor $Colors.Info
        
        try {
            $result = & $step.Function
            if (-not $result) {
                Write-Log "Step failed: $($step.Name)" "ERROR"
                $success = $false
                
                $continue = Read-Host "Continue installation? (y/N)"
                if ($continue -notmatch "^[Yy]") {
                    break
                }
            }
        } catch {
            Write-Log "Step error: $($step.Name) - $_" "ERROR