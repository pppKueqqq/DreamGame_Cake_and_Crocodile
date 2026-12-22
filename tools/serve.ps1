# 蛋糕與鱷魚：網頁版本機伺服器（Windows 內建的 PowerShell 5.1 以上即可，不用安裝任何東西）
# 只聽 127.0.0.1（這台電腦自己），同網路的其他電腦、網際網路都連不到。
# 用法：點兩下儲存庫最上層的「啟動網頁版.bat」，或在 PowerShell 執行：
#   powershell -ExecutionPolicy Bypass -File tools\serve.ps1 [-Port 8060] [-NoBrowser]
param(
    [int]$Port = 8060,
    [switch]$NoBrowser
)

$ErrorActionPreference = 'Stop'
$root = [System.IO.Path]::GetFullPath((Join-Path (Join-Path $PSScriptRoot '..') 'web'))
if (-not (Test-Path -LiteralPath (Join-Path $root 'index.html'))) {
    Write-Host "找不到 $root 裡的 index.html，網頁版還沒匯出。" -ForegroundColor Red
    exit 1
}

$mime = @{
    '.html' = 'text/html; charset=utf-8'
    '.js'   = 'text/javascript; charset=utf-8'
    '.wasm' = 'application/wasm'
    '.pck'  = 'application/octet-stream'
    '.png'  = 'image/png'
    '.svg'  = 'image/svg+xml'
    '.ico'  = 'image/x-icon'
    '.json' = 'application/json'
    '.css'  = 'text/css; charset=utf-8'
}

$listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $Port)
try {
    $listener.Start()
} catch {
    Write-Host "連接埠 $Port 被占用了。可能已經開著一個伺服器（直接開 http://127.0.0.1:$Port/ 試試），或改用 -Port 8061。" -ForegroundColor Red
    exit 1
}

$url = "http://127.0.0.1:$Port/"
Write-Host ''
Write-Host "  蛋糕與鱷魚 網頁版已啟動：$url" -ForegroundColor Green
Write-Host '  只有這台電腦連得到。要關掉伺服器，關閉這個視窗或按 Ctrl+C。'
Write-Host ''
if (-not $NoBrowser) { Start-Process $url }

function Send-Response($stream, [int]$code, [string]$status, [string]$type, [byte[]]$body, [string]$filePath, [bool]$headOnly) {
    if ($filePath) { $length = (Get-Item -LiteralPath $filePath).Length } else { $length = $body.Length }
    $header = "HTTP/1.1 $code $status`r`nContent-Type: $type`r`nContent-Length: $length`r`nCache-Control: no-cache`r`nConnection: close`r`n`r`n"
    $hb = [System.Text.Encoding]::ASCII.GetBytes($header)
    $stream.Write($hb, 0, $hb.Length)
    if ($headOnly) { return }
    if ($filePath) {
        $fs = [System.IO.File]::OpenRead($filePath)
        try { $fs.CopyTo($stream) } finally { $fs.Dispose() }
    } elseif ($body.Length -gt 0) {
        $stream.Write($body, 0, $body.Length)
    }
}

$notFound = [System.Text.Encoding]::ASCII.GetBytes('404 Not Found')
$notAllowed = [System.Text.Encoding]::ASCII.GetBytes('405 Method Not Allowed')

try {
    while ($true) {
        $client = $listener.AcceptTcpClient()
        try {
            $stream = $client.GetStream()
            $reader = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::ASCII, $false, 4096, $true)
            $requestLine = $reader.ReadLine()
            while ($true) {
                $line = $reader.ReadLine()
                if ($null -eq $line -or $line -eq '') { break }
            }
            if (-not $requestLine) { continue }
            $parts = $requestLine.Split(' ')
            $method = $parts[0]
            $headOnly = ($method -eq 'HEAD')
            if ($method -ne 'GET' -and -not $headOnly) {
                Send-Response $stream 405 'Method Not Allowed' 'text/plain' $notAllowed $null $false
                continue
            }
            $path = [System.Uri]::UnescapeDataString($parts[1].Split('?')[0])
            if ($path.TrimStart('/') -eq '') { $path = '/index.html' }
            $relative = $path.TrimStart('/').Replace('/', [System.IO.Path]::DirectorySeparatorChar)
            $full = [System.IO.Path]::GetFullPath((Join-Path $root $relative))
            $inside = $full.StartsWith($root + [System.IO.Path]::DirectorySeparatorChar, [System.StringComparison]::OrdinalIgnoreCase)
            if (-not $inside -or -not (Test-Path -LiteralPath $full -PathType Leaf)) {
                Send-Response $stream 404 'Not Found' 'text/plain' $notFound $null $headOnly
                continue
            }
            $ext = [System.IO.Path]::GetExtension($full).ToLower()
            if ($mime.ContainsKey($ext)) { $type = $mime[$ext] } else { $type = 'application/octet-stream' }
            Send-Response $stream 200 'OK' $type $null $full $headOnly
        } catch {
            # 瀏覽器中途取消下載之類的連線錯誤，忽略即可
        } finally {
            $client.Close()
        }
    }
} finally {
    $listener.Stop()
}
