function Stop-OpenCodeProcess {
    <#
    .SYNOPSIS
    Stops processes running the package-managed OpenCode executable.

    .DESCRIPTION
    Warns before stopping matching processes and waits for them to exit.

    .PARAMETER ExecutablePath
    The full path to the package-managed executable.

    .EXAMPLE
    Stop-OpenCodeProcess -ExecutablePath 'C:\tools\OpenCode2\opencode.exe'

    .OUTPUTS
    None.

    .NOTES
    Other OpenCode installations are not stopped.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [string]$ExecutablePath
    )

    $processes = @(Get-Process -Name 'opencode' -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $ExecutablePath })
    if ($processes.Count -eq 0) {
        return
    }

    Write-Warning 'Running OpenCode sessions will be terminated in 10 seconds. Press Ctrl+C to cancel.'
    Start-Sleep -Seconds 10

    $processes = @(Get-Process -Name 'opencode' -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $ExecutablePath })
    foreach ($process in $processes) {
        try {
            Stop-Process -InputObject $process -Force -ErrorAction Stop
        }
        catch {
            if (-not $process.HasExited) {
                throw
            }
        }

        if (-not $process.WaitForExit(10000)) {
            throw "OpenCode process $($process.Id) did not exit."
        }
    }
}
