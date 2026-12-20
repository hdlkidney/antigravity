$ErrorActionPreference = "Stop"

$repoDir = $PSScriptRoot
$git = "C:\Program Files\Git\cmd\git.exe"

if (-not (Test-Path $git)) {
    $git = "git"
}

$status = & $git -C $repoDir status --porcelain
if ([string]::IsNullOrWhiteSpace($status)) {
    Write-Output "沒有偵測到新的或修改過的檔案，無需推送。"
    exit 0
}

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
& $git -C $repoDir add .
& $git -C $repoDir commit -m "Auto update: $timestamp"
& $git -C $repoDir push origin main

Write-Output "已完成自動提交並推送至 GitHub。"
