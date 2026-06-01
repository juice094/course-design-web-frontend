# 课程设计答辩演示 — 一键启动脚本
# 用法：右键 "使用 PowerShell 运行"，或在终端执行：.\start-demo.ps1
# 日期：2026-06-01

param(
    [switch]$OnlyWeb,
    [switch]$OnlyGame,
    [switch]$OnlyWorker
)

# 端口规划：
#   5173 → 教务数据可视化管理系统（Portal + 后台 + school-homepage 静态文件）
#   5174 → 数值计算实验室（Vue + Web Worker）
#   5175 → Web技术大学（Moxn 独立 Vue 项目）
#   8080 → Prairie King Lite（Canvas 游戏）

$projects = @()

# ---------- 项目1：教务管理系统 ----------
if (-not $OnlyGame -and -not $OnlyWorker) {
    $projects += @{
        Name     = '教务数据可视化管理系统'
        Path     = $PSScriptRoot
        Command  = 'pnpm dev'
        Port     = 5173
    }
}

# ---------- 项目2：Canvas 游戏 ----------
$gamePath = 'C:\Users\22414\dev\course-design-canvas-game'
if (Test-Path $gamePath) {
    if (-not $OnlyWeb -and -not $OnlyWorker) {
        $projects += @{
            Name     = 'Prairie King Lite (Canvas游戏)'
            Path     = $gamePath
            Command  = 'npx serve . -p 8080 --no-clipboard'
            Port     = 8080
        }
    }
}

# ---------- 项目3：Web Worker 数值计算实验室 ----------
$workerPath = 'C:\Users\22414\dev\vue-web-worker-lab'
if (Test-Path $workerPath) {
    if (-not $OnlyWeb -and -not $OnlyGame) {
        $projects += @{
            Name     = '数值计算实验室 (Web Worker)'
            Path     = $workerPath
            Command  = 'pnpm dev --port 5174'
            Port     = 5174
        }
    }
}

# ---------- 项目4：Web技术大学 (Moxn) ----------
$moxnPath = Join-Path $PSScriptRoot 'school-homepage' 'moxn'
if (Test-Path (Join-Path $moxnPath 'package.json')) {
    if (-not $OnlyGame -and -not $OnlyWorker) {
        $projects += @{
            Name     = 'Web技术大学 (Moxn)'
            Path     = $moxnPath
            Command  = 'npx vite --port 5175'
            Port     = 5175
        }
    }
}

# ============ 启动逻辑 ============

Write-Host ''
Write-Host '========================================' -ForegroundColor Cyan
Write-Host '  课程设计答辩演示 — 一键启动' -ForegroundColor Cyan
Write-Host '========================================' -ForegroundColor Cyan
Write-Host ''

Write-Host "本次将启动 $($projects.Count) 个演示服务：" -ForegroundColor Yellow
foreach ($p in $projects) {
    Write-Host "  • $($p.Name)" -ForegroundColor White
    Write-Host "    http://localhost:$($p.Port)" -ForegroundColor Gray
}
Write-Host ''

$confirm = Read-Host '确认启动？(Y/n)'
if ($confirm -and $confirm -notmatch '^[Yy]') {
    Write-Host '已取消。' -ForegroundColor Red
    exit
}

$processes = @()

foreach ($p in $projects) {
    Write-Host "`n[启动] $($p.Name) ..." -ForegroundColor Green

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'powershell.exe'
    $psi.Arguments = "-NoExit -Command `"Write-Host '=== $($p.Name) :$($p.Port) ===' -ForegroundColor Cyan; cd '$($p.Path)'; $($p.Command)`""
    $psi.WorkingDirectory = $p.Path

    $proc = [System.Diagnostics.Process]::Start($psi)
    $processes += $proc

    Start-Sleep -Seconds 2
}

# 打开演示导航页
$demoHtml = 'C:\Users\22414\dev\课程设计演示.html'
if (Test-Path $demoHtml) {
    Start-Process $demoHtml
}

Write-Host ''
Write-Host '========================================' -ForegroundColor Cyan
Write-Host '  所有服务已启动！' -ForegroundColor Cyan
Write-Host '========================================' -ForegroundColor Cyan
Write-Host ''
Write-Host '  教务系统:     http://localhost:5173/edu-admin-pro/#/portal'
Write-Host '  Canvas游戏:   http://localhost:8080'
Write-Host '  Web Worker:   http://localhost:5174'
Write-Host '  Web技术大学:  http://localhost:5175'
Write-Host ''
Write-Host '按任意键关闭所有服务窗口...' -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')

foreach ($proc in $processes) {
    if (-not $proc.HasExited) {
        Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
    }
}

Write-Host '已清理。' -ForegroundColor Green
