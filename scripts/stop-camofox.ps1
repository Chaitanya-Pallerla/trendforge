<#
.SYNOPSIS
  Stop camofox-browser: the server listening on the port (with its whole process tree) and any
  leftover camoufox.exe browser processes.
#>
param([int]$Port = 9377)

$stopped = 0
$pids = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue |
  Select-Object -ExpandProperty OwningProcess -Unique
foreach ($p in $pids) {
  if ($p -gt 0) { cmd /c "taskkill /PID $p /T /F >nul 2>&1"; $stopped++ }
}
# Browser processes orphaned by a crashed or killed server
Get-Process camoufox -ErrorAction SilentlyContinue | ForEach-Object {
  cmd /c "taskkill /PID $($_.Id) /T /F >nul 2>&1"; $stopped++
}
Write-Output ("camofox: " + $(if ($stopped) { "stopped $stopped process tree(s)" } else { "not running" }))
