<#
.SYNOPSIS
  Serves the website folder over http://localhost so index.html can load config.json.

.EXAMPLE
  .\Start-WebServer.ps1
  .\Start-WebServer.ps1 -Port 9000 -NoBrowser

  If scripts are blocked:
  powershell -ExecutionPolicy Bypass -File .\Start-WebServer.ps1

  Press Ctrl+C to stop. Only this computer can connect (localhost), and no
  administrator rights are needed.
#>
param(
    [int]$Port = 8080,
    [string]$Root = $PSScriptRoot,
    [switch]$NoBrowser
)

$ErrorActionPreference = 'Stop'
if (-not $Root) { $Root = (Get-Location).Path }
$Root = (Resolve-Path -LiteralPath $Root).Path.TrimEnd('\', '/')

$mime = @{
    '.html' = 'text/html; charset=utf-8'
    '.htm'  = 'text/html; charset=utf-8'
    '.css'  = 'text/css; charset=utf-8'
    '.js'   = 'text/javascript; charset=utf-8'
    '.json' = 'application/json; charset=utf-8'
    '.txt'  = 'text/plain; charset=utf-8'
    '.md'   = 'text/plain; charset=utf-8'
    '.svg'  = 'image/svg+xml'
    '.png'  = 'image/png'
    '.jpg'  = 'image/jpeg'
    '.jpeg' = 'image/jpeg'
    '.gif'  = 'image/gif'
    '.webp' = 'image/webp'
    '.ico'  = 'image/x-icon'
    '.woff' = 'font/woff'
    '.woff2'= 'font/woff2'
}

$prefix   = "http://localhost:$Port/"
$listener = [System.Net.HttpListener]::new()
$listener.Prefixes.Add($prefix)

try {
    $listener.Start()
}
catch {
    Write-Host "Could not start the server on $prefix" -ForegroundColor Red
    Write-Host "The port may already be in use. Try: .\Start-WebServer.ps1 -Port 9000" -ForegroundColor Yellow
    Write-Host $_.Exception.Message
    exit 1
}

Write-Host "Serving $Root"
Write-Host "Site:  $prefix"
Write-Host "Admin: ${prefix}admin.html"
Write-Host "Press Ctrl+C to stop."

if (-not $NoBrowser) { Start-Process $prefix }

function Send-Text($res, [int]$code, [string]$text) {
    $bytes = [Text.Encoding]::UTF8.GetBytes($text)
    $res.StatusCode = $code
    $res.ContentType = 'text/plain; charset=utf-8'
    $res.ContentLength64 = $bytes.Length
    $res.OutputStream.Write($bytes, 0, $bytes.Length)
}

try {
    while ($listener.IsListening) {
        # Poll so Ctrl+C can interrupt the wait.
        $task = $listener.GetContextAsync()
        while (-not $task.AsyncWaitHandle.WaitOne(200)) { }
        $ctx = $task.Result
        $req = $ctx.Request
        $res = $ctx.Response

        try {
            if ($req.HttpMethod -notin 'GET', 'HEAD') {
                Send-Text $res 405 'Method not allowed'
                continue
            }

            $rel = [Uri]::UnescapeDataString($req.Url.AbsolutePath).TrimStart('/')
            if (-not $rel) { $rel = 'index.html' }

            $path = [IO.Path]::GetFullPath((Join-Path $Root $rel))

            # Block paths that escape the site folder (e.g. ..\..\)
            if (-not $path.StartsWith($Root + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
                Send-Text $res 403 'Forbidden'
                Write-Host "403 $($req.Url.AbsolutePath)" -ForegroundColor Yellow
                continue
            }

            if (Test-Path -LiteralPath $path -PathType Container) {
                $path = Join-Path $path 'index.html'
            }

            if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
                Send-Text $res 404 "Not found: $($req.Url.AbsolutePath)"
                Write-Host "404 $($req.Url.AbsolutePath)" -ForegroundColor Yellow
                continue
            }

            $ext = [IO.Path]::GetExtension($path).ToLowerInvariant()
            $type = $mime[$ext]
            if (-not $type) { $type = 'application/octet-stream' }

            $bytes = [IO.File]::ReadAllBytes($path)
            $res.StatusCode = 200
            $res.ContentType = $type
            $res.ContentLength64 = $bytes.Length
            $res.Headers.Add('Cache-Control', 'no-store')   # always serve the latest config.json
            if ($req.HttpMethod -eq 'GET') {
                $res.OutputStream.Write($bytes, 0, $bytes.Length)
            }
            Write-Host "200 $($req.Url.AbsolutePath)"
        }
        catch {
            Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
            try { Send-Text $res 500 'Server error' } catch { }
        }
        finally {
            $res.Close()
        }
    }
}
finally {
    $listener.Stop()
    $listener.Close()
    Write-Host 'Server stopped.'
}
