# 早晨问候脚本模板
# 功能：每天7:00发送通用早晨问候
# 说明：这是一个模板脚本，用户需要根据实际情况进行配置

Write-Host "🌅 早晨问候脚本启动..." -ForegroundColor Cyan
Write-Host "时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor White
Write-Host ""

# 配置信息 - 用户需要修改这些配置
$config = @{
    UserId = "YOUR_FEISHU_USER_ID"              # 用户的飞书用户ID（需要修改）
    EnableWeather = $true                       # 是否包含天气信息
    Location = "北京"                           # 天气查询地点（根据需要修改）
    CustomGreeting = $false                     # 是否使用自定义问候语
}

# 获取当前时间信息
$currentTime = Get-Date
$hour = $currentTime.Hour
$minute = $currentTime.Minute
$dayOfWeek = @("周日", "周一", "周二", "周三", "周四", "周五", "周六")[$currentTime.DayOfWeek.value__]
$date = $currentTime.ToString("yyyy年M月d日")

# 根据时间生成通用问候语
if ($hour -lt 12) {
    $timeGreeting = "早上好"
} elseif ($hour -lt 18) {
    $timeGreeting = "下午好"
} else {
    $timeGreeting = "晚上好"
}

# 生成通用问候部分
$greetingSection = @"
🌅 **$timeGreeting！** 

今天是 **$date $dayOfWeek**，现在是 **$($hour.ToString('00')):$($minute.ToString('00'))**。

新的一天开始了，祝您今天工作顺利，心情愉快！
"@

# 天气信息部分（如果启用）
$weatherSection = ""
if ($config.EnableWeather) {
    try {
        Write-Host "🌤️  获取天气信息..." -ForegroundColor Yellow
        $weatherInfo = openclaw skill run weather --location $config.Location 2>$null
        
        if ($weatherInfo) {
            $weatherSection = @"

🌤️ **今日天气 - $($config.Location)**
$weatherInfo

👕 穿衣建议：根据天气情况选择合适的衣物。
"@
        } else {
            $weatherSection = @"

🌤️ **天气提示**
今天记得查看实时天气预报。
"@
        }
    } catch {
        Write-Host "⚠️  获取天气信息失败" -ForegroundColor Red
        $weatherSection = @"

🌤️ **天气提示**
建议查看当地天气预报。
"@
    }
}

# 今日提醒部分（通用）
$reminderSection = @"

📋 **今日提醒**
1. 检查今日重要事项
2. 合理安排工作时间
3. 注意休息，保持精力
4. 完成计划中的任务
"@

# 组合完整消息
$fullMessage = @"
$greetingSection
$weatherSection
$reminderSection

---
*OpenClaw助手*
*发送时间：$(Get-Date -Format 'HH:mm')*
"@

Write-Host "📝 生成问候消息完成" -ForegroundColor Green
Write-Host "消息长度: $($fullMessage.Length) 字符" -ForegroundColor White
Write-Host ""

# 检查配置
if ($config.UserId -eq "YOUR_FEISHU_USER_ID") {
    Write-Host "❌ 配置错误：请先修改脚本中的 UserId 配置" -ForegroundColor Red
    Write-Host "   打开脚本文件，找到 UserId 配置项并修改为您的飞书用户ID" -ForegroundColor Yellow
    exit 1
}

# 发送消息
try {
    Write-Host "📤 发送消息到飞书..." -ForegroundColor Yellow
    Write-Host "  目标用户: $($config.UserId)" -ForegroundColor White
    
    # 检查OpenClaw是否可用
    $openclawCheck = openclaw --version 2>$null
    if (-not $openclawCheck) {
        throw "OpenClaw 未找到，请确保已正确安装"
    }
    
    # 发送消息
    $result = openclaw feishu send --user $config.UserId --message $fullMessage 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ 消息发送成功！" -ForegroundColor Green
        Write-Host "  时间: $(Get-Date -Format 'HH:mm:ss')" -ForegroundColor White
        
        # 记录日志
        $logEntry = @"
[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] 早晨问候发送成功
用户: $($config.UserId)
消息长度: $($fullMessage.Length) 字符
"@
        $logEntry | Out-File -FilePath "$PSScriptRoot\morning-greeting.log" -Append -Encoding UTF8
        
    } else {
        Write-Host "❌ 消息发送失败" -ForegroundColor Red
        Write-Host "  错误信息: $result" -ForegroundColor DarkRed
        
        # 记录错误日志
        $errorLog = @"
[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] 早晨问候发送失败
用户: $($config.UserId)
错误: $result
"@
        $errorLog | Out-File -FilePath "$PSScriptRoot\morning-greeting-error.log" -Append -Encoding UTF8
    }
    
} catch {
    Write-Host "❌ 发送过程出现异常" -ForegroundColor Red
    Write-Host "  异常信息: $_" -ForegroundColor DarkRed
    
    # 记录异常日志
    $exceptionLog = @"
[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] 早晨问候脚本异常
异常: $_
"@
    $exceptionLog | Out-File -FilePath "$PSScriptRoot\morning-greeting-exception.log" -Append -Encoding UTF8
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "      脚本执行完成" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

# 显示配置说明
Write-Host ""
Write-Host "🔧 配置说明：" -ForegroundColor Yellow
Write-Host "  1. 修改 UserId: 设置为您的飞书用户ID" -ForegroundColor White
Write-Host "  2. 修改 Location: 设置您所在的城市" -ForegroundColor White
Write-Host "  3. 启用/禁用天气: 设置 EnableWeather = `$true/`$false" -ForegroundColor White
Write-Host "  4. 自定义问候语: 设置 CustomGreeting = `$true 并修改问候内容" -ForegroundColor White

Write-Host ""
Write-Host "💡 使用建议：" -ForegroundColor Gray
Write-Host "  1. 通过Windows任务计划程序设置定时执行" -ForegroundColor White
Write-Host "  2. 定期检查日志文件，确保发送正常" -ForegroundColor White
Write-Host "  3. 根据个人需求自定义问候内容" -ForegroundColor White

# 短暂暂停后退出
Start-Sleep -Seconds 2