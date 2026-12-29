# 이 폴더의 overlay.ps1을 여는 바탕화면 바로가기를 만든다. 폴더를 옮기면 다시 실행.
param([string]$Desktop = [Environment]::GetFolderPath('Desktop'))
$ErrorActionPreference = 'Stop'
Get-ChildItem $PSScriptRoot -File | Unblock-File
$s = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $Desktop 'Babylon.lnk'))
$s.TargetPath = 'powershell.exe'
$s.Arguments = "-NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$(Join-Path $PSScriptRoot 'overlay.ps1')`""
$s.WorkingDirectory = $PSScriptRoot
$s.WindowStyle = 7
$s.IconLocation = "$(Join-Path $PSScriptRoot 'babylon.ico'),0"
$s.Save()
Write-Host '바탕화면에 "Babylon" 바로가기를 만들었습니다.'
