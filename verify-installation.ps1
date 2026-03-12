# OpenClaw Windows 安装验证脚本
# 作者：开心豆
# 日期：2026年3月12日
# 功能：验证OpenClaw在Windows上的完整安装

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "    OpenClaw Windows 安装验证" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# 验证结果跟踪
$validationResults = @()

function Add-ValidationResult {
    param(
        [string]$Component,
        [string]$Status,
        [string]$Message,
        [bool]$IsCritical = $false
    )
    
    $result = [PSCustomObject]@{
        Component = $Component
        Status = $Status
        Message = $Message
        IsCritical = $IsCritical
        Timestamp = Get-Date -Format "HH:mm:ss"
    }
    
    $validationResults += $result
    
    # 显示结果
    $color = switch ($Status) {
        "PASS" { "Green" }
        "WARN" { "Yellow" }
        "FAIL" { "Red" }
        "INFO" { "Gray" }
        default { "White" }
    }
    
    $symbol = switch ($Status) {
        "PASS" { "✅" }
        "WARN" { "⚠️ " }
        "FAIL" { "❌" }
        "INFO" { "ℹ️ " }
        default { "•" }
    }
    
    Write-Host "$symbol $Component: $Message" -ForegroundColor $color
}

Write-Host "🔍 开始系统验证..." -ForegroundColor Yellow
Write-Host ""

# ==================== 第1部分：系统环境检查 ====================
Write-Host "1. 系统环境检查" -ForegroundColor Cyan
Write-Host "----------------" -ForegroundColor Cyan

# 1.1 检查Windows版本
try {
    $osInfo = Get-ComputerInfo -Property "WindowsProductName", "WindowsVersion", "OsHardwareAbstractionLayer"
    $windowsVersion = $osInfo.WindowsVersion
    $isWindows11 = $osInfo.WindowsProductName -like "*Windows 11*"
    
    if ($isWindows11) {
        Add-ValidationResult -Component "Windows版本" -Status "PASS" -Message "Windows 11 ($windowsVersion)" -IsCritical $true
    } elseif ($osInfo.WindowsProductName -like "*Windows 10*") {
        Add-ValidationResult -Component "Windows版本" -Status "WARN" -Message "Windows 10 ($windowsVersion)，建议升级到Windows 11" -IsCritical $false
    } else {
        Add-ValidationResult -Component "Windows版本" -Status "FAIL" -Message "$($osInfo.WindowsProductName)，需要Windows 10/11" -IsCritical $true
    }
} catch {
    Add-ValidationResult -Component "Windows版本" -Status "WARN" -Message "无法获取版本信息" -IsCritical $false
}

# 1.2 检查PowerShell版本
$psVersion = $PSVersionTable.PSVersion
if ($psVersion.Major -ge 5) {
    Add-ValidationResult -Component "PowerShell" -Status "PASS" -Message "版本 $psVersion" -IsCritical $true
} else {
    Add-ValidationResult -Component "PowerShell" -Status "FAIL" -Message "版本 $psVersion，需要5.1或更高" -IsCritical $true
}

# 1.3 检查内存
try {
    $memory = Get-CimInstance -ClassName Win32_ComputerSystem | Select-Object TotalPhysicalMemory
    $memoryGB = [math]::Round($memory.TotalPhysicalMemory / 1GB, 1)
    
    if ($memoryGB -ge 8) {
        Add-ValidationResult -Component "系统内存" -Status "PASS" -Message "${memoryGB}GB (>= 8GB)" -IsCritical $false
    } elseif ($memoryGB -ge 4) {
        Add-ValidationResult -Component "系统内存" -Status "WARN" -Message "${memoryGB}GB，建议升级到8GB或更高" -IsCritical $false
    } else {
        Add-ValidationResult -Component "系统内存" -Status "FAIL" -Message "${memoryGB}GB，内存不足" -IsCritical $true
    }
} catch {
    Add-ValidationResult -Component "系统内存" -Status "INFO" -Message "无法获取内存信息" -IsCritical $false
}

# 1.4 检查磁盘空间
try {
    $drive = Get-PSDrive -Name C
    $freeSpaceGB = [math]::Round($drive.Free / 1GB, 1)
    
    if ($freeSpaceGB -ge 20) {
        Add-ValidationResult -Component "磁盘空间" -Status "PASS" -Message "C盘剩余${freeSpaceGB}GB (>= 20GB)" -IsCritical $false
    } elseif ($freeSpaceGB -ge 10) {
        Add-ValidationResult -Component "磁盘空间" -Status "WARN" -Message "C盘剩余${freeSpaceGB}GB，建议清理空间" -IsCritical $false
    } else {
        Add-ValidationResult -Component "磁盘空间" -Status "FAIL" -Message "C盘剩余${freeSpaceGB}GB，空间不足" -IsCritical $true
    }
} catch {
    Add-ValidationResult -Component "磁盘空间" -Status "INFO" -Message "无法获取磁盘空间信息" -IsCritical $false
}

Write-Host ""

# ==================== 第2部分：基础软件检查 ====================
Write-Host "2. 基础软件检查" -ForegroundColor Cyan
Write-Host "----------------" -ForegroundColor Cyan

# 2.1 检查Node.js
try {
    $nodeVersion = node --version 2>$null
    if ($nodeVersion) {
        $nodeMajor = [int]($nodeVersion -replace '^v(\d+)\..*', '$1')
        if ($nodeMajor -ge 18) {
            Add-ValidationResult -Component "Node.js" -Status "PASS" -Message $nodeVersion -IsCritical $true
        } else {
            Add-ValidationResult -Component "Node.js" -Status "FAIL" -Message "$nodeVersion，需要v18或更高" -IsCritical $true
        }
    } else {
        Add-ValidationResult -Component "Node.js" -Status "FAIL" -Message "未安装" -IsCritical $true
    }
} catch {
    Add-ValidationResult -Component "Node.js" -Status "FAIL" -Message "检查失败" -IsCritical $true
}

# 2.2 检查npm
try {
    $npmVersion = npm --version 2>$null
    if ($npmVersion) {
        Add-ValidationResult -Component "npm" -Status "PASS" -Message $npmVersion -IsCritical $true
    } else {
        Add-ValidationResult -Component "npm" -Status "FAIL" -Message "未安装" -IsCritical $true
    }
} catch {
    Add-ValidationResult -Component "npm" -Status "FAIL" -Message "检查失败" -IsCritical $true
}

# 2.3 检查Git
try {
    $gitVersion = git --version 2>$null
    if ($gitVersion) {
        Add-ValidationResult -Component "Git" -Status "PASS" -Message $gitVersion -IsCritical $false
    } else {
        Add-ValidationResult -Component "Git" -Status "WARN" -Message "未安装（某些技能可能需要）" -IsCritical $false
    }
} catch {
    Add-ValidationResult -Component "Git" -Status "WARN" -Message "检查失败" -IsCritical $false
}

Write-Host ""

# ==================== 第3部分：OpenClaw核心检查 ====================
Write-Host "3. OpenClaw核心检查" -ForegroundColor Cyan
Write-Host "-------------------" -ForegroundColor Cyan

# 3.1 检查OpenClaw CLI
try {
    $openclawVersion = openclaw --version 2>$null
    if ($openclawVersion) {
        Add-ValidationResult -Component "OpenClaw CLI" -Status "PASS" -Message $openclawVersion -IsCritical $true
    } else {
        Add-ValidationResult -Component "OpenClaw CLI" -Status "FAIL" -Message "未安装" -IsCritical $true
    }
} catch {
    Add-ValidationResult -Component "OpenClaw CLI" -Status "FAIL" -Message "检查失败" -IsCritical $true
}

# 3.2 检查OpenClaw Gateway
try {
    $gatewayStatus = openclaw gateway status 2>$null
    if ($LASTEXITCODE -eq 0) {
        Add-ValidationResult -Component "OpenClaw Gateway" -Status "PASS" -Message "服务运行正常" -IsCritical $true
    } else {
        Add-ValidationResult -Component "OpenClaw Gateway" -Status "FAIL" -Message "服务未运行" -IsCritical $true
    }
} catch {
    Add-ValidationResult -Component "OpenClaw Gateway" -Status "FAIL" -Message "检查失败" -IsCritical $true
}

# 3.3 检查工作空间目录
$workspacePath = "$env:USERPROFILE\.openclaw\workspace"
if (Test-Path $workspacePath) {
    Add-ValidationResult -Component "工作空间" -Status "PASS" -Message "目录存在: $workspacePath" -IsCritical $false
} else {
    Add-ValidationResult -Component "工作空间" -Status "WARN" -Message "目录不存在，运行`openclaw init`创建" -IsCritical $false
}

# 3.4 检查配置文件
$configPath = "$env:USERPROFILE\.openclaw\config.json"
if (Test-Path $configPath) {
    Add-ValidationResult -Component "配置文件" -Status "PASS" -Message "存在: $configPath" -IsCritical $false
} else {
    Add-ValidationResult -Component "配置文件" -Status "WARN" -Message "不存在，需要创建" -IsCritical $false
}

Write-Host ""

# ==================== 第4部分：飞书插件检查 ====================
Write-Host "4. 飞书插件检查" -ForegroundColor Cyan
Write-Host "----------------" -ForegroundColor Cyan

# 4.1 检查飞书环境变量
$requiredEnvVars = @("FEISHU_APP_ID", "FEISHU_APP_SECRET", "FEISHU_VERIFICATION_TOKEN")
$envVarStatus = "PASS"
$missingVars = @()

foreach ($var in $requiredEnvVars) {
    $value = [Environment]::GetEnvironmentVariable($var, "User")
    if ([string]::IsNullOrEmpty($value)) {
        $value = [Environment]::GetEnvironmentVariable($var, "Machine")
    }
    
    if ([string]::IsNullOrEmpty($value)) {
        $envVarStatus = "FAIL"
        $missingVars += $var
    }
}

if ($envVarStatus -eq "PASS") {
    Add-ValidationResult -Component "飞书环境变量" -Status "PASS" -Message "所有必需变量已设置" -IsCritical $true
} else {
    Add-ValidationResult -Component "飞书环境变量" -Status "FAIL" -Message "缺少变量: $($missingVars -join ', ')" -IsCritical $true
}

# 4.2 测试飞书连接
try {
    $feishuTest = openclaw feishu test 2>&1
    if ($LASTEXITCODE -eq 0) {
        Add-ValidationResult -Component "飞书连接" -Status "PASS" -Message "连接正常" -IsCritical $true
    } else {
        Add-ValidationResult -Component "飞书连接" -Status "FAIL" -Message "连接失败: $feishuTest" -IsCritical $true
    }
} catch {
    Add-ValidationResult -Component "飞书连接" -Status "FAIL" -Message "测试异常" -IsCritical $true
}

Write-Host ""

# ==================== 第5部分：技能检查 ====================
Write-Host "5. 技能检查" -ForegroundColor Cyan
Write-Host "-------------" -ForegroundColor Cyan

# 5.1 检查ClawHub
try {
    $clawhubVersion = clawhub --version 2>$null
    if ($clawhubVersion) {
        Add-ValidationResult -Component "ClawHub" -Status "PASS" -Message $clawhubVersion -IsCritical $false
    } else {
        Add-ValidationResult -Component "ClawHub" -Status "WARN" -Message "未安装，技能管理需要" -IsCritical $false
    }
} catch {
    Add-ValidationResult -Component "ClawHub" -Status "WARN" -Message "检查失败" -IsCritical $false
}

# 5.2 检查核心技能目录
$skillsPath = "$env:USERPROFILE\.openclaw\workspace\skills"
if (Test-Path $skillsPath) {
    $skillCount = (Get-ChildItem $skillsPath -Directory | Measure-Object).Count
    Add-ValidationResult -Component "技能目录" -Status "PASS" -Message "存在，包含${skillCount}个技能" -IsCritical $false
} else {
    Add-ValidationResult -Component "技能目录" -Status "WARN" -Message "不存在，运行技能安装脚本" -IsCritical $false
}

# 5.3 检查关键技能
$criticalSkills = @("feishu-doc", "file-manager", "brave-search")
foreach ($skill in $criticalSkills) {
    $skillPath = "$skillsPath\$skill"
    if (Test-Path $skillPath) {
        Add-ValidationResult -Component "技能: $skill" -Status "PASS" -Message "已安装" -IsCritical $false
    } else {
        Add-ValidationResult -Component "技能: $skill" -Status "WARN" -Message "未安装" -IsCritical $false
    }
}

Write-Host ""

# ==================== 第6部分：总结报告 ====================
Write-Host "6. 验证总结报告" -ForegroundColor Cyan
Write-Host "----------------" -ForegroundColor Cyan

# 统计结果
$total = $validationResults.Count
$pass = ($validationResults | Where-Object { $_.Status -eq "PASS" }).Count
$warn = ($validationResults | Where-Object { $_.Status -eq "WARN" }).Count
$fail = ($validationResults | Where-Object { $_.Status -eq "FAIL" }).Count
$info = ($validationResults | Where-Object { $_.Status -eq "INFO" }).Count

# 检查关键失败
$criticalFails = $validationResults | Where-Object { $_.Status -eq "FAIL" -and $_.IsCritical -eq $true }

Write-Host "📊 验证统计：" -ForegroundColor Yellow
Write-Host "  总计检查: $total 项" -ForegroundColor White
Write-Host "  通过: $pass 项" -ForegroundColor Green
Write-Host "  警告: $warn 项" -ForegroundColor Yellow
Write-Host "  失败: $fail 项" -ForegroundColor Red
Write-Host "  信息: $info 项" -ForegroundColor Gray

Write-Host ""

if ($criticalFails.Count -gt 0) {
    Write-Host "❌ 关键问题发现：" -ForegroundColor Red
    foreach ($fail in $criticalFails) {
        Write-Host "  • $($fail.Component): $($fail.Message)" -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "⚠️  安装存在问题，需要解决上述关键问题后才能正常使用。" -ForegroundColor Red
} elseif ($fail -gt 0) {
    Write-Host "⚠️  存在非关键问题，建议修复以获得更好体验。" -ForegroundColor Yellow
} else {
    Write-Host "✅ 所有关键检查通过！OpenClaw 可以正常使用。" -ForegroundColor Green
}

Write-Host ""

# 提供建议
Write-Host "🔧 建议操作：" -ForegroundColor Cyan
if ($criticalFails.Count -gt 0) {
    Write-Host "  1. 解决所有关键失败项（红色标记）" -ForegroundColor White
}
if ($warn -gt 0) {
    Write-Host "  2. 处理警告项（黄色标记）以优化体验" -ForegroundColor White
}
Write-Host "  3. 运行技能安装脚本: .\install-skills.ps1" -ForegroundColor White
Write-Host "  4. 测试消息发送: openclaw feishu send --message '测试'" -ForegroundColor White
Write-Host "  5. 配置定时任务（参考主指南）" -ForegroundColor White

Write-Host ""

# 保存详细报告
$reportPath = "$PSScriptRoot\validation-report-$(Get-Date -Format 'yyyyMMdd-HHmmss').txt"
$reportContent = @"
OpenClaw Windows 安装验证报告
生成时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
系统: $($osInfo.WindowsProductName) $($osInfo.WindowsVersion)

验证结果统计:
  总计: $total 项
  通过: $pass 项
  警告: $warn 项  
  失败: $fail 项
  信息: $info 项

详细结果:
$($validationResults | Format-Table -Property Component, Status, Message, Timestamp -AutoSize | Out-String)

建议:
$(if ($criticalFails.Count -gt 0) {
    "存在关键问题，需要立即解决："
    foreach ($fail in $criticalFails) {
        "• $($fail.Component): $($fail.Message)"
    }
} elseif ($fail -gt 0) {
    "存在非关键问题，建议修复。"
} else {
    "所有检查通过，系统可以正常使用。"
})
"@

$reportContent | Out-File -FilePath $reportPath -Encoding UTF8
Write-Host "📄 详细报告已保存: $reportPath" -ForegroundColor Green

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "      验证完成 - 开心豆 😊" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

# 等待用户按键
Write-Host ""
Write-Host "按任意键退出..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")