<#
.SYNOPSIS
  Register (or remove) a Windows Task Scheduler job that runs scripts\daily.ps1 every day.

.EXAMPLE
  .\scripts\install-schedule.ps1                 # daily at 07:00, camofox force-stopped at 09:00
  .\scripts\install-schedule.ps1 -At 07:30
  .\scripts\install-schedule.ps1 -Uninstall

.NOTES
  Runs as the current user while logged on (no password stored). If the PC is off or asleep at the
  scheduled time, it runs as soon as possible afterwards.
#>
param(
  [string]$At = '07:00',
  # Safety shutdown: camofox is force-stopped at this time every day, whoever started it.
  [string]$StopAt = '09:00',
  [string]$TaskName = 'TrendForge Daily',
  [switch]$Uninstall
)
$StopTaskName = 'TrendForge Camofox Stop'

if ($Uninstall) {
  Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
  Unregister-ScheduledTask -TaskName $StopTaskName -Confirm:$false -ErrorAction SilentlyContinue
  Write-Host "Removed scheduled tasks '$TaskName' and '$StopTaskName'."
  return
}

$script = Join-Path $PSScriptRoot 'daily.ps1'
$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
  -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$script`"" `
  -WorkingDirectory (Split-Path -Parent $PSScriptRoot)
$trigger = New-ScheduledTaskTrigger -Daily -At $At
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
  -RunOnlyIfNetworkAvailable -ExecutionTimeLimit (New-TimeSpan -Hours 1) -MultipleInstances IgnoreNew
$principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Limited

Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings `
  -Principal $principal -Description 'TrendForge: collect trends via camofox-browser and push to GitHub' -Force | Out-Null

$stopScript = Join-Path $PSScriptRoot 'stop-camofox.ps1'
$stopAction = New-ScheduledTaskAction -Execute 'powershell.exe' `
  -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$stopScript`""
$stopSettings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
  -ExecutionTimeLimit (New-TimeSpan -Minutes 5) -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName $StopTaskName -Action $stopAction -Trigger (New-ScheduledTaskTrigger -Daily -At $StopAt) `
  -Settings $stopSettings -Principal $principal -Description 'TrendForge: make sure camofox-browser is not left running' -Force | Out-Null

$info = Get-ScheduledTask -TaskName $TaskName | Get-ScheduledTaskInfo
Write-Host "Scheduled '$TaskName' daily at $At. Next run: $($info.NextRunTime)"
Write-Host "Scheduled '$StopTaskName' daily at $StopAt (stops camofox if still running)."
Write-Host "Run it now with:  Start-ScheduledTask -TaskName '$TaskName'"
