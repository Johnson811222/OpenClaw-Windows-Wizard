# OpenClaw 工作空间整理脚本
# 作者：开心豆
# 日期：2026年3月12日
# 功能：自动整理OpenClaw工作空间，创建标准目录结构

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "      OpenClaw 工作空间整理工具" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# 配置
$workspaceRoot = "$env:USERPROFILE\.openclaw\workspace"
$backupDir = "$workspaceRoot\backups"
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

# 标准目录结构
$standardDirs = @{
    "01-projects" = "项目目录 - 完整的项目（有明确目标和交付物）"
    "02-tools"    = "工具脚本 - 可重复使用的工具脚本"
    "03-docs"     = "文档资料 - 文档和说明文件"
    "04-memory"   = "记忆系统 - 记忆和总结文件"
    "05-configs"  = "配置文件 - 配置和身份文件"
    "06-backups"  = "备份文件 - 备份和归档文件"
    "07-temp"     = "临时文件 - 临时工作文件"
    "08-archive"  = "归档文件 - 历史项目归档"
}

# 文件分类规则
$fileRules = @{
    # 项目文件模式
    "Project" = @{
        Patterns = @("*.md", "README*", "*.json", "*.yaml", "*.yml", "package.json")
        Description = "项目配置文件"
        TargetDir = "01-projects"
    }
    
    # 脚本文件模式
    "Script" = @{
        Patterns = @("*.ps1", "*.sh", "*.bat", "*.cmd", "*.py")
        Description = "脚本文件"
        TargetDir = "02-tools"
    }
    
    # 文档文件模式
    "Document" = @{
        Patterns = @("*.txt", "*.docx", "*.pdf", "*.md", "*.rst")
        Description = "文档文件"
        TargetDir = "03-docs"
    }
    
    # 记忆文件模式
    "Memory" = @{
        Patterns = @("*memory*", "*summary*", "*log*", "*.log")
        Description = "记忆和日志文件"
        TargetDir = "04-memory"
    }
    
    # 配置文件模式
    "Config" = @{
        Patterns = @("config*", "*.json", "*.yaml", "*.yml", "*.env", "*.ini")
        Description = "配置文件"
        TargetDir = "05-configs"
    }
}

function Show-Header {
    param([string]$Title)
    Write-Host ""
    Write-Host "=== $Title ===" -ForegroundColor Cyan
    Write-Host ""
}

function Create-Backup {
    Show-Header "创建备份"
    
    if (-not (Test-Path $backupDir)) {
        New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
        Write-Host "✅ 创建备份目录: $backupDir" -ForegroundColor Green
    }
    
    $backupFile = "$backupDir\workspace-backup-$timestamp.zip"
    
    try {
        # 创建备份
        Compress-Archive -Path "$workspaceRoot\*" -DestinationPath $backupFile -CompressionLevel Optimal
        Write-Host "✅ 工作空间备份创建成功: $backupFile" -ForegroundColor Green
        return $true
    } catch {
        Write-Host "❌ 备份创建失败: $_" -ForegroundColor Red
        return $false
    }
}

function Create-StandardDirs {
    Show-Header "创建标准目录结构"
    
    $createdCount = 0
    $existingCount = 0
    
    foreach ($dirName in $standardDirs.Keys) {
        $fullPath = Join-Path $workspaceRoot $dirName
        
        if (Test-Path $fullPath) {
            Write-Host "   📁 $dirName (已存在)" -ForegroundColor Gray
            $existingCount++
        } else {
            New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
            Write-Host "   ✅ $dirName - $($standardDirs[$dirName])" -ForegroundColor Green
            $createdCount++
            
            # 为某些目录创建README
            if ($dirName -in @("01-projects", "02-tools", "03-docs")) {
                $readmePath = Join-Path $fullPath "README.md"
                $readmeContent = @"
# $dirName

$($standardDirs[$dirName])

## 使用说明
- 将相关文件放入此目录
- 保持文件组织有序
- 定期清理不需要的文件

## 文件命名规范
- 使用有意义的名称
- 避免特殊字符
- 使用连字符而不是空格

---
*由OpenClaw工作空间整理工具创建*
"@
                $readmeContent | Out-File -FilePath $readmePath -Encoding UTF8
            }
        }
    }
    
    Write-Host ""
    Write-Host "📊 目录创建统计：" -ForegroundColor Yellow
    Write-Host "  新建目录: $createdCount 个" -ForegroundColor Green
    Write-Host "  已存在目录: $existingCount 个" -ForegroundColor Gray
    Write-Host "  总计目录: $($standardDirs.Count) 个" -ForegroundColor White
}

function Analyze-Workspace {
    Show-Header "分析工作空间"
    
    if (-not (Test-Path $workspaceRoot)) {
        Write-Host "❌ 工作空间目录不存在: $workspaceRoot" -ForegroundColor Red
        return $null
    }
    
    # 获取所有文件
    $allFiles = Get-ChildItem -Path $workspaceRoot -File -Recurse | Where-Object {
        $_.DirectoryName -ne $backupDir  # 排除备份目录
    }
    
    Write-Host "📁 工作空间位置: $workspaceRoot" -ForegroundColor White
    Write-Host "📄 文件总数: $($allFiles.Count) 个" -ForegroundColor White
    Write-Host ""
    
    # 按类型统计
    Write-Host "📊 文件类型统计：" -ForegroundColor Yellow
    $typeStats = $allFiles | Group-Object Extension | Sort-Object Count -Descending | Select-Object -First 10
    
    foreach ($type in $typeStats) {
        $percent = [math]::Round(($type.Count / $allFiles.Count) * 100, 1)
        Write-Host "   $($type.Name.PadRight(8)) $($type.Count.ToString().PadLeft(4)) 个 ($percent%)" -ForegroundColor White
    }
    
    # 按目录统计
    Write-Host ""
    Write-Host "📊 目录分布统计：" -ForegroundColor Yellow
    $dirStats = $allFiles | Group-Object DirectoryName | Sort-Object Count -Descending | Select-Object -First 5
    
    foreach ($dir in $dirStats) {
        $dirName = $dir.Name.Replace($workspaceRoot, ".")
        $percent = [math]::Round(($dir.Count / $allFiles.Count) * 100, 1)
        Write-Host "   $($dirName.PadRight(30)) $($dir.Count.ToString().PadLeft(4)) 个 ($percent%)" -ForegroundColor White
    }
    
    return $allFiles
}

function Classify-Files {
    param([array]$Files)
    
    Show-Header "文件分类"
    
    $classified = @()
    $unclassified = @()
    
    foreach ($file in $Files) {
        $classifiedFlag = $false
        
        foreach ($ruleName in $fileRules.Keys) {
            $rule = $fileRules[$ruleName]
            
            foreach ($pattern in $rule.Patterns) {
                if ($file.Name -like $pattern) {
                    $file | Add-Member -NotePropertyName "Category" -NotePropertyValue $ruleName -Force
                    $file | Add-Member -NotePropertyName "TargetDir" -NotePropertyValue $rule.TargetDir -Force
                    $file | Add-Member -NotePropertyName "Description" -NotePropertyValue $rule.Description -Force
                    
                    $classified += $file
                    $classifiedFlag = $true
                    break
                }
            }
            
            if ($classifiedFlag) { break }
        }
        
        if (-not $classifiedFlag) {
            $file | Add-Member -NotePropertyName "Category" -NotePropertyValue "Unclassified" -Force
            $file | Add-Member -NotePropertyName "TargetDir" -NotePropertyValue "07-temp" -Force
            $file | Add-Member -NotePropertyName "Description" -NotePropertyValue "未分类文件" -Force
            
            $unclassified += $file
        }
    }
    
    # 显示分类结果
    Write-Host "📊 分类统计：" -ForegroundColor Yellow
    $categoryStats = $classified | Group-Object Category | Sort-Object Count -Descending
    
    foreach ($cat in $categoryStats) {
        $percent = [math]::Round(($cat.Count / $Files.Count) * 100, 1)
        Write-Host "   $($cat.Name.PadRight(15)) $($cat.Count.ToString().PadLeft(4)) 个 ($percent%)" -ForegroundColor White
    }
    
    if ($unclassified.Count -gt 0) {
        $unclassifiedPercent = [math]::Round(($unclassified.Count / $Files.Count) * 100, 1)
        Write-Host "   $("未分类".PadRight(15)) $($unclassified.Count.ToString().PadLeft(4)) 个 ($unclassifiedPercent%)" -ForegroundColor Yellow
    }
    
    Write-Host ""
    Write-Host "✅ 文件分类完成" -ForegroundColor Green
    Write-Host "   已分类: $($classified.Count) 个" -ForegroundColor White
    Write-Host "   未分类: $($unclassified.Count) 个" -ForegroundColor $(if ($unclassified.Count -gt 0) { "Yellow" } else { "White" })
    
    return @{
        Classified = $classified
        Unclassified = $unclassified
        All = $classified + $unclassified
    }
}

function Organize-Files {
    param([hashtable]$Classification)
    
    Show-Header "整理文件"
    
    $movedCount = 0
    $skippedCount = 0
    $errorCount = 0
    
    foreach ($file in $Classification.All) {
        $targetDir = Join-Path $workspaceRoot $file.TargetDir
        $targetPath = Join-Path $targetDir $file.Name
        
        # 确保目标目录存在
        if (-not (Test-Path $targetDir)) {
            New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
        }
        
        # 检查是否已经在正确位置
        if ($file.DirectoryName -eq $targetDir) {
            Write-Host "   ⏭️  $($file.Name) (已在正确位置)" -ForegroundColor Gray
            $skippedCount++
            continue
        }
        
        # 检查目标文件是否已存在
        if (Test-Path $targetPath) {
            # 处理重名文件
            $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
            $newName = "$($file.BaseName)-$timestamp$($file.Extension)"
            $targetPath = Join-Path $targetDir $newName
            Write-Host "   ⚠️  $($file.Name) → $newName (重名文件)" -ForegroundColor Yellow
        } else {
            Write-Host "   📄 $($file.Name) → $($file.TargetDir)/" -ForegroundColor White
        }
        
        # 移动文件
        try {
            Move-Item -Path $file.FullName -Destination $targetPath -Force
            $movedCount++
        } catch {
            Write-Host "   ❌ 移动失败: $_" -ForegroundColor Red
            $errorCount++
        }
    }
    
    Write-Host ""
    Write-Host "📊 整理统计：" -ForegroundColor Yellow
    Write-Host "  移动文件: $movedCount 个" -ForegroundColor Green
    Write-Host "  跳过文件: $skippedCount 个" -ForegroundColor Gray
    Write-Host "  错误文件: $errorCount 个" -ForegroundColor $(if ($errorCount -gt 0) { "Red" } else { "White" })
    
    return @{
        Moved = $movedCount
        Skipped = $skippedCount
        Errors = $errorCount
    }
}

function Generate-Report {
    param(
        [hashtable]$Classification,
        [hashtable]$OrganizationStats
    )
    
    Show-Header "生成整理报告"
    
    $reportPath = Join-Path $workspaceRoot "workspace-organization-report-$timestamp.md"
    
    $reportContent = @"
# OpenClaw 工作空间整理报告

## 基本信息
- **整理时间**: $(Get-Date -Format 'yyyy年M月d日 HH:mm:ss')
- **工作空间**: $workspaceRoot
- **备份文件**: $backupDir\workspace-backup-$timestamp.zip

## 整理统计
- **总文件数**: $($Classification.All.Count) 个
- **已分类文件**: $($Classification.Classified.Count) 个
- **未分类文件**: $($Classification.Unclassified.Count) 个
- **移动文件**: $($OrganizationStats.Moved) 个
- **跳过文件**: $($OrganizationStats.Skipped) 个
- **错误文件**: $($OrganizationStats.Errors) 个

## 文件分类详情

### 按类别统计
$($Classification.All | Group-Object Category | ForEach-Object {
    "• **$($_.Name)**: $($_.Count) 个文件"
} | Out-String)

### 按目标目录统计
$($Classification.All | Group-Object TargetDir | Sort-Object Name | ForEach-Object {
    $dirInfo = $standardDirs[$_.Name]
    "• **$($_.Name)**: $($_.Count) 个文件 - $dirInfo"
} | Out-String)

## 目录结构
\`
$workspaceRoot
$(foreach ($dir in $standardDirs.Keys | Sort-Object) {
    "├── $dir/ - $($standardDirs[$dir])"
})
\`

## 建议和后续步骤

### 立即操作
1. **检查备份**: 确认备份文件已正确创建
2. **验证文件**: 检查重要文件是否在正确位置
3. **清理临时文件**: 定期清理 `07-temp` 目录

### 长期维护
1. **定期整理**: 建议每周运行一次整理脚本
2. **文件命名**: 使用有意义的文件名，避免特殊字符
3. **目录规范**: 新项目放在 `01-projects` 目录下
4. **备份策略**: 重要文件定期备份到 `06-backups`

### 自定义配置
如需修改分类规则，编辑脚本中的 `\$fileRules` 变量。

## 未分类文件
$($Classification.Unclassified | ForEach-Object {
    "• $($_.Name) - 移动到 `07-temp` 目录"
} | Out-String)

---
*报告由 OpenClaw 工作空间整理工具生成*
*工具版本: 1.0.0*
*作者: 开心豆 😊*
"@

    $reportContent | Out-File -FilePath $reportPath -Encoding UTF8
    Write-Host "✅ 整理报告已生成: $reportPath" -ForegroundColor Green
    
    return $reportPath
}

# ==================== 主程序 ====================
Write-Host "开始整理工作空间..." -ForegroundColor Green
Write-Host "工作空间根目录: $workspaceRoot" -ForegroundColor White
Write-Host ""

# 1. 创建备份
$backupResult = Create-Backup
if (-not $backupResult) {
    Write-Host "⚠️  备份创建失败，继续操作可能存在风险" -ForegroundColor Yellow
    $confirm = Read-Host "是否继续？(y/N)"
    if ($confirm -ne "y") {
        Write-Host "操作已取消" -ForegroundColor Yellow
        exit 0
    }
}

# 2. 创建标准目录
Create-StandardDirs

# 3. 分析工作空间
$files = Analyze-Workspace
if ($null -eq $files) {
    Write-Host "❌ 无法分析工作空间，操作终止" -ForegroundColor Red
    exit 1
}

# 4. 分类文件
$classification = Classify-Files -Files $files

# 5. 整理文件
$orgStats = Organize-Files -Classification $classification

# 6. 生成报告
$reportPath = Generate-Report -Classification $classification -OrganizationStats $orgStats

# 7. 显示总结
Show-Header "整理完成总结"

Write-Host "🎉 工作空间整理完成！" -ForegroundColor Green
Write-Host ""
Write-Host "📊 最终统计：" -ForegroundColor Yellow
Write-Host "  处理文件总数: $($classification.All.Count) 个" -ForegroundColor White
Write-Host "  创建标准目录: $($standardDirs.Count) 个" -ForegroundColor White
Write-Host "  生成整理报告: $reportPath" -ForegroundColor White
Write-Host "  创建时间备份: $backupDir\workspace-backup-$timestamp.zip" -ForegroundColor White

Write-Host ""
Write-Host "🔧 后续操作建议：" -ForegroundColor Cyan
Write-Host "  1. 查看整理报告了解详细情况" -ForegroundColor White
Write-Host "  2. 检查重要文件是否在正确位置" -ForegroundColor White
Write-Host "  3. 清理临时目录 (07-temp) 中的未分类文件" -ForegroundColor White
Write-Host "  4. 配置定时整理任务（可选）" -ForegroundColor White

Write-Host ""
Write-Host "⏰ 定时整理配置（可选）：" -ForegroundColor Gray
Write-Host "  # 创建每周整理任务" -ForegroundColor White
Write-Host "  `$action = New-ScheduledTaskAction -Execute 'PowerShell.exe' -Argument `"-File '$PSScriptRoot\workspace-organizer.ps1'`"" -ForegroundColor White
Write-Host "  `$trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Sunday -At 2:00AM" -ForegroundColor White
Write-Host "  Register-ScheduledTask -TaskName 'OpenClawWorkspaceOrganizer' -Action `$action -Trigger `$trigger" -ForegroundColor White

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "      整理完成 - 开心豆 😊" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

# 等待用户按键
Write-Host ""
Write-Host "按任意键退出..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")