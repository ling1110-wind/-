# 星钻圣诞树 · 稳健启动器
# 自动找 Python（找不到就用 PowerShell 内置静态服务器）、自动扫照片、端口被占用自动复用或换端口
$ErrorActionPreference = 'Continue'
Set-Location -LiteralPath $PSScriptRoot

Write-Host ''
Write-Host '  * 星钻圣诞树 · Diamond Starlight Tree' -ForegroundColor Cyan
Write-Host ''

$scanCode = "import json, os`nos.makedirs('photos', exist_ok=True)`nexts = ('.jpg', '.jpeg', '.png', '.webp', '.gif')`nfiles = sorted(f for f in os.listdir('photos') if not f.startswith('.') and f.lower().endswith(exts))`nopen('photos/manifest.json', 'w', encoding='utf-8').write(json.dumps(files, ensure_ascii=False, indent=2))`nprint(len(files))"

# ---------- 1. 找 Python ----------
$pyExe = $null
foreach ($c in @('python', 'python3', 'py')) {
  $cmd = Get-Command $c -ErrorAction SilentlyContinue
  if ($cmd) { $pyExe = $cmd.Source; break }
}
if (-not $pyExe) {
  $guess = @(
    (Join-Path $env:SystemRoot 'py.exe'),
    (Join-Path $env:LOCALAPPDATA 'Programs\Python\Python313\python.exe'),
    (Join-Path $env:LOCALAPPDATA 'Programs\Python\Python312\python.exe'),
    (Join-Path $env:LOCALAPPDATA 'Programs\Python\Python311\python.exe'),
    'C:\Python313\python.exe',
    'C:\Python312\python.exe'
  )
  foreach ($g in $guess) { if ($g -and (Test-Path -LiteralPath $g)) { $pyExe = $g; break } }
}

if ($pyExe) {
  Write-Host "  Python: $pyExe"
  $count = (& $pyExe -c $scanCode 2>&1 | Select-Object -Last 1)
  Write-Host "  photos 文件夹照片数: $count"
} else {
  Write-Host '  未检测到 Python，改用 PowerShell 内置静态服务器（功能一致，无需安装任何东西）。'
}

# ---------- 2. 选端口 ----------
function Test-TreeServer([int]$p) {
  try {
    $r = Invoke-WebRequest -Uri "http://127.0.0.1:$p/" -UseBasicParsing -TimeoutSec 2
    return ($r.Content -like '*星钻圣诞树*')
  } catch { return $false }
}
function Test-PortBusy([int]$p) {
  return [bool](Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue)
}

$port = 8932
$reuse = $false
while ($port -le 8950) {
  if (-not (Test-PortBusy $port)) { break }
  if (Test-TreeServer $port) { $reuse = $true; break }
  Write-Host "  端口 $port 被其它程序占用，改用 $($port + 1) ..."
  $port++
}
if ($port -gt 8950) {
  Write-Host '  [错误] 8932-8950 端口全部被占用。' -ForegroundColor Red
  exit 1
}

$url = "http://127.0.0.1:$port/"
Write-Host ''
Write-Host "  == 本地地址: $url" -ForegroundColor Green

if ($reuse) {
  Write-Host '  检测到圣诞树已经在运行，直接打开浏览器即可，本窗口可以直接关掉。'
  Start-Process $url
  exit 0
}

# ---------- 3. 起服务 ----------
$mime = @{
  '.html' = 'text/html; charset=utf-8'; '.htm' = 'text/html; charset=utf-8'
  '.css' = 'text/css; charset=utf-8'; '.js' = 'text/javascript; charset=utf-8'
  '.mjs' = 'text/javascript; charset=utf-8'; '.json' = 'application/json; charset=utf-8'
  '.png' = 'image/png'; '.jpg' = 'image/jpeg'; '.jpeg' = 'image/jpeg'
  '.webp' = 'image/webp'; '.gif' = 'image/gif'; '.svg' = 'image/svg+xml'
  '.wasm' = 'application/wasm'; '.task' = 'application/octet-stream'
  '.txt' = 'text/plain; charset=utf-8'; '.mp3' = 'audio/mpeg'; '.m4a' = 'audio/mp4'
  '.woff2' = 'font/woff2'; '.ico' = 'image/x-icon'
}

function Start-BuiltinServer([int]$listenPort, [string]$root) {
  $listener = New-Object System.Net.HttpListener
  $listener.Prefixes.Add("http://127.0.0.1:$listenPort/")
  $listener.Start()
  Write-Host '  (PowerShell 内置服务器已启动，Ctrl+C 或关闭窗口即停止)'
  while ($listener.IsListening) {
    try { $ctx = $listener.GetContext() } catch { break }
    try {
      $rel = [System.Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
      if ([string]::IsNullOrWhiteSpace($rel)) { $rel = 'index.html' }
      $full = Join-Path $root $rel
      if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
        $ctx.Response.StatusCode = 404
        $ctx.Response.Close()
        continue
      }
      $bytes = [System.IO.File]::ReadAllBytes($full)
      $ext = [System.IO.Path]::GetExtension($full).ToLower()
      if ($mime.ContainsKey($ext)) { $ctx.Response.ContentType = $mime[$ext] }
      else { $ctx.Response.ContentType = 'application/octet-stream' }
      $ctx.Response.ContentLength64 = $bytes.Length
      $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
      $ctx.Response.OutputStream.Close()
    } catch {
      try { $ctx.Response.StatusCode = 500; $ctx.Response.Close() } catch {}
    }
  }
}

Write-Host '  浏览器会自动打开；玩完后关闭本窗口即可停止服务。'
Write-Host ''
Start-Process $url
try {
  if ($pyExe) {
    & $pyExe -m http.server $port --bind 127.0.0.1
  } else {
    Start-BuiltinServer $port $PSScriptRoot
  }
} catch {
  Write-Host ''
  Write-Host "  [服务异常退出] $($_.Exception.Message)" -ForegroundColor Red
  Read-Host '  按回车键关闭窗口'
  exit 1
}
