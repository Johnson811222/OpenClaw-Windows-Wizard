# 早晨问候脚本 - 开心豆定制版
# 作者：开心豆
# 日期：2026年3月12日
# 功能：每天7:00发送个性化早晨问候

Write-Host "🌅 早晨问候脚本启动..." -ForegroundColor Cyan
Write-Host "时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor White
Write-Host ""

# 配置信息
$config = @{
    UserId = "ou_8156ee1158132a9df669373a9fd60275"  # Johson的飞书用户ID
    EnableWeather = $true                           # 是否包含天气信息
    EnableNews = $false                             # 是否包含新闻简报（可单独配置）
    Location = "上海"                               # 天气查询地点
}

# 获取当前时间信息
$currentTime = Get-Date
$hour = $currentTime.Hour
$minute = $currentTime.Minute
$dayOfWeek = @("周日", "周一", "周二", "周三", "周四", "周五", "周六")[$currentTime.DayOfWeek.value__]
$chineseDate = $currentTime.ToString("yyyy年M月d日")

# 根据时间生成问候语
if ($hour -lt 12) {
    $timeGreeting = "早上好"
} elseif ($hour -lt 18) {
    $timeGreeting = "下午好"
} else {
    $timeGreeting = "晚上好"
}

# 生成个性化问候部分
$greetingSection = @"
🌅 **$timeGreeting，Johson！** 😊

今天是 **$chineseDate $dayOfWeek**，现在是 **$($hour.ToString('00')):$($minute.ToString('00'))**。

新的一天开始啦！愿你今天：
✨ 充满能量，精神饱满
💪 工作顺利，效率翻倍
😊 心情愉快，笑容常伴
"@

# 安全提醒部分（针对Johson的通勤情况）
$safetyReminder = @"
🚗 **安全驾驶提醒**
今天开车30公里到浦东张江，请注意：
• 提前检查车况，确保安全
• 保持安全车距，谨慎驾驶
• 避开高峰拥堵，规划路线
• 保持良好心态，平安到达

💡 小贴士：可以听听音乐或播客，让通勤更愉快！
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

👕 穿衣建议：根据天气情况选择合适的衣物，注意保暖防雨。
"@
        } else {
            $weatherSection = @"
🌤️ **天气提示**
今天记得查看实时天气，合理安排出行。
"@
        }
    } catch {
        Write-Host "⚠️  获取天气信息失败: $_" -ForegroundColor Red
        $weatherSection = @"
🌤️ **天气提示**
今天记得关注天气预报，合理安排行程。
"@
    }
}

# 正能量鼓励部分
$encouragementSection = @"
💫 **今日正能量**
"每一天都是新的开始，每一次努力都算数。"
"不要因为昨天的疲惫，错过今天的精彩。"
"你比自己想象的更强大，今天也要加油！"

🎯 **今日目标建议**
1. 完成最重要的3件事
2. 保持专注，避免多任务
3. 适当休息，保持精力
4. 记录成就，庆祝进步
"@

# 早餐建议部分
$breakfastSection = @"
☕ **早餐提醒**
记得吃营养早餐，为一天的工作提供能量：
• 蛋白质：鸡蛋、牛奶、豆浆
• 碳水化合物：全麦面包、燕麦
• 维生素：水果、蔬菜
• 水分：温水、茶或咖啡

🍎 健康小提示：早餐是一天中最重要的一餐，不要跳过哦！
"@

# 组合完整消息
$fullMessage = @"
$greetingSection

$safetyReminder

$weatherSection

$encouragementSection

$breakfastSection

---
🎊 **开心豆的祝福**
愿你今天一切顺利，收获满满！
有任何需要，随时召唤我。 😊

*你的专属助手 - 开心豆*
*发送时间：$(Get-Date -Format 'HH:mm')*
"@

Write-Host "📝 生成问候消息完成" -ForegroundColor Green
Write-Host "消息长度: $($fullMessage.Length) 字符" -ForegroundColor White
Write-Host ""

# 发送消息
try {
    Write-Host "📤 发送消息到飞书..." -ForegroundColor Yellow
    
    # 检查OpenClaw和飞书插件是否可用
    $openclawCheck = openclaw --version 2>$null
    if (-not $openclawCheck) {
        throw "OpenClaw 未找到，请确保已正确安装"
    }
    
    # 发送消息
    Write-Host "  目标用户: $($config.UserId)" -ForegroundColor White
    Write-Host "  正在发送..." -ForegroundColor White
    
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
堆栈: $($_.ScriptStackTrace)
"@
    $exceptionLog | Out-File -FilePath "$PSScriptRoot\morning-greeting-exception.log" -Append -Encoding UTF8
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "      脚本执行完成" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

# 显示执行摘要
Write-Host ""
Write-Host "📊 执行摘要：" -ForegroundColor Yellow
Write-Host "  执行时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor White
Write-Host "  目标用户: $($config.UserId)" -ForegroundColor White
Write-Host "  包含模块: 问候、安全提醒、鼓励、早餐建议" -ForegroundColor White
Write-Host "  天气信息: $(if ($config.EnableWeather) { '已包含' } else { '未包含' })" -ForegroundColor White
Write-Host "  新闻简报: $(if ($config.EnableNews) { '已包含' } else { '未包含' })" -ForegroundColor White

Write-Host ""
Write-Host "🔧 配置说明：" -ForegroundColor Gray
Write-Host "  修改用户ID: 编辑脚本中的 `UserId` 变量" -ForegroundColor White
Write-Host "  启用天气: 设置 `EnableWeather = `$true" -ForegroundColor White
Write-Host "  更改地点: 修改 `Location` 变量" -ForegroundColor White
Write-Host "  日志文件: morning-greeting.log" -ForegroundColor White

Write-Host ""
Write-Host "💡 使用建议：" -ForegroundColor Gray
Write-Host "  1. 通过Windows任务计划程序设置每天7:00自动执行" -ForegroundColor White
Write-Host "  2. 定期检查日志文件，确保发送正常" -ForegroundColor White
Write-Host "  3. 根据季节调整问候内容和穿衣建议" -ForegroundColor White
Write-Host "  4. 可以结合新闻简报技能，添加新闻摘要" -ForegroundColor White

Write-Host ""
Write-Host "🎉 祝你今天愉快！ - 开心豆 😊" -ForegroundColor Green

# 短暂暂停后退出
Start-Sleep -Seconds 3