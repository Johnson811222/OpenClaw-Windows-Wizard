# OpenClaw 技能安装脚本 for Windows
# 作者：开心豆
# 日期：2026年3月12日

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "      OpenClaw 技能安装脚本" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# 检查是否以管理员身份运行
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "⚠️  建议以管理员身份运行此脚本以获得最佳体验" -ForegroundColor Yellow
    Write-Host "   右键点击 PowerShell -> 以管理员身份运行" -ForegroundColor Yellow
    Write-Host ""
}

# 核心技能列表（18个技能）
$coreSkills = @(
    # 飞书相关技能
    "feishu-doc",          # 飞书文档操作
    "feishu-drive",        # 飞书云盘管理  
    "feishu-wiki",         # 飞书知识库
    "feishu-perm",         # 飞书权限管理
    
    # 开发工具技能
    "github",              # GitHub 集成
    "gog",                 # Google Workspace
    
    # 系统管理技能
    "healthcheck",         # 安全健康检查
    "openai-whisper",      # 语音转文字
    "skill-creator",       # 技能创建工具
    "summarize",           # 内容摘要
    "tmux",                # 远程终端管理
    
    # 信息服务技能
    "weather",             # 天气查询
    "brave-search",        # 网页搜索
    "news-summary",        # 新闻摘要
    
    # AI 和自我改进技能
    "self-improving",      # 自我改进代理
    "self-improvement",    # 自我改进（增强版）
    "agent-browser",       # 浏览器自动化
    
    # 自动化技能
    "auto-updater",        # 自动更新
    "file-manager",        # 文件管理
    "find-skills"          # 技能发现
)

# 可选技能（根据需要安装）
$optionalSkills = @(
    "clawhub",             # 技能管理工具（通常已全局安装）
    "weather",             # 天气查询（已在核心列表）
    "news-summary"         # 新闻摘要（已在核心列表）
)

Write-Host "📊 安装统计：" -ForegroundColor Yellow
Write-Host "  核心技能: $($coreSkills.Count) 个" -ForegroundColor White
Write-Host "  可选技能: $($optionalSkills.Count) 个" -ForegroundColor White
Write-Host "  总计: $($coreSkills.Count + $optionalSkills.Count) 个技能" -ForegroundColor White
Write-Host ""

# 检查 ClawHub 是否已安装
Write-Host "🔍 检查 ClawHub 安装..." -ForegroundColor Yellow
try {
    $clawhubVersion = clawhub --version 2>$null
    if ($clawhubVersion) {
        Write-Host "  ✅ ClawHub 已安装: $clawhubVersion" -ForegroundColor Green
    } else {
        Write-Host "  ❌ ClawHub 未安装，正在安装..." -ForegroundColor Red
        npm install -g clawhub
        Write-Host "  ✅ ClawHub 安装完成" -ForegroundColor Green
    }
} catch {
    Write-Host "  ❌ ClawHub 检查失败，正在安装..." -ForegroundColor Red
    npm install -g clawhub
    Write-Host "  ✅ ClawHub 安装完成" -ForegroundColor Green
}

Write-Host ""
Write-Host "🚀 开始安装核心技能..." -ForegroundColor Green
Write-Host ""

$successCount = 0
$failCount = 0
$skippedCount = 0

# 安装核心技能
for ($i = 0; $i -lt $coreSkills.Count; $i++) {
    $skill = $coreSkills[$i]
    $progress = [math]::Round(($i + 1) / $coreSkills.Count * 100, 1)
    
    Write-Host "[$progress%] 安装技能: $skill" -ForegroundColor Yellow -NoNewline
    
    try {
        # 检查技能是否已安装
        $skillPath = "$env:USERPROFILE\.openclaw\workspace\skills\$skill"
        if (Test-Path $skillPath) {
            Write-Host " (已存在，跳过)" -ForegroundColor Gray
            $skippedCount++
            continue
        }
        
        # 安装技能
        $output = clawhub install $skill 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host " ✅" -ForegroundColor Green
            $successCount++
        } else {
            Write-Host " ❌" -ForegroundColor Red
            Write-Host "   错误信息: $output" -ForegroundColor DarkRed
            $failCount++
        }
        
        # 添加延迟，避免请求过快
        if ($i -lt $coreSkills.Count - 1) {
            Start-Sleep -Seconds 1
        }
        
    } catch {
        Write-Host " ❌ (异常)" -ForegroundColor Red
        Write-Host "   异常信息: $_" -ForegroundColor DarkRed
        $failCount++
    }
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "          安装结果统计" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "📈 安装统计：" -ForegroundColor White
Write-Host "  成功安装: $successCount 个" -ForegroundColor Green
Write-Host "  安装失败: $failCount 个" -ForegroundColor Red
Write-Host "  跳过（已存在）: $skippedCount 个" -ForegroundColor Gray
Write-Host "  总计处理: $($coreSkills.Count) 个" -ForegroundColor White

Write-Host ""
Write-Host "📁 技能安装位置：" -ForegroundColor Yellow
Write-Host "  $env:USERPROFILE\.openclaw\workspace\skills\" -ForegroundColor White

Write-Host ""
Write-Host "🔧 验证安装：" -ForegroundColor Yellow
Write-Host "  查看已安装技能: clawhub list" -ForegroundColor White
Write-Host "  测试飞书技能: openclaw skill test feishu-doc" -ForegroundColor White
Write-Host "  测试文件管理: openclaw skill test file-manager" -ForegroundColor White

Write-Host ""
Write-Host "🎉 安装完成！" -ForegroundColor Green
Write-Host ""

# 提供后续步骤建议
Write-Host "📋 后续步骤建议：" -ForegroundColor Cyan
Write-Host "  1. 验证飞书连接: openclaw feishu test" -ForegroundColor White
Write-Host "  2. 测试消息发送: openclaw feishu send --message '测试消息'" -ForegroundColor White
Write-Host "  3. 整理工作空间: openclaw skill run file-manager --action organize" -ForegroundColor White
Write-Host "  4. 配置定时任务: 参考主指南的定时任务部分" -ForegroundColor White

Write-Host ""
Write-Host "💡 提示：" -ForegroundColor Yellow
Write-Host "  - 如果某些技能安装失败，可以单独重试: clawhub install <技能名>" -ForegroundColor White
Write-Host "  - 查看技能详情: clawhub info <技能名>" -ForegroundColor White
Write-Host "  - 搜索更多技能: clawhub search <关键词>" -ForegroundColor White

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "      脚本执行完成 - 开心豆 😊" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

# 等待用户按键
Write-Host ""
Write-Host "按任意键退出..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")