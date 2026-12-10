$ErrorActionPreference = 'Stop'

Describe 'px-proxy startup arguments' {
    BeforeAll {
        function Get-PackageParameters {}
        function Get-ToolsLocation {}
        function Install-ChocolateyZipPackage {}
        function Install-BinFile {}
    }
    BeforeEach {
        $env:ChocolateyInstall = Join-Path $TestDrive 'chocolatey'
        New-Item -ItemType Directory -Path $env:ChocolateyInstall -Force | Out-Null

        Mock Get-ToolsLocation { $TestDrive }
        Mock Install-ChocolateyZipPackage {}
        Mock Install-BinFile {}
        Mock Get-ChildItem {
            [PSCustomObject]@{ FullName = (Join-Path $TestDrive 'PxProxy/px.exe') }
        } -ParameterFilter { $Filter -eq 'px.exe' }
        Mock Get-ScheduledTask { $null }
        Mock New-ScheduledTaskTrigger {
            [Microsoft.Management.Infrastructure.CimInstance]::new('MSFT_TaskTrigger', 'Root/Microsoft/Windows/TaskScheduler')
        }
        Mock New-ScheduledTaskPrincipal {
            [Microsoft.Management.Infrastructure.CimInstance]::new('MSFT_TaskPrincipal', 'Root/Microsoft/Windows/TaskScheduler')
        }
        Mock New-ScheduledTaskSettingsSet {
            [Microsoft.Management.Infrastructure.CimInstance]::new('MSFT_TaskSettings', 'Root/Microsoft/Windows/TaskScheduler')
        }
        Mock New-ScheduledTaskAction {
            $action = [Microsoft.Management.Infrastructure.CimInstance]::new('MSFT_TaskExecAction', 'Root/Microsoft/Windows/TaskScheduler')
            $action.PSObject.TypeNames.Insert(0, 'Microsoft.Management.Infrastructure.CimInstance#MSFT_TaskAction')
            $action
        }
        Mock Register-ScheduledTask {}
        Mock Unregister-ScheduledTask {}
    }

    It 'passes StartupArguments to the scheduled task action' {
        # Arrange
        Mock Get-PackageParameters {
            @{ Startup = $true; StartupArguments = '--auth=NTLM --verbose' }
        }

        # Act
        & (Join-Path $PSScriptRoot 'tools/chocolateyInstall.ps1')

        # Assert
        Should -Invoke New-ScheduledTaskAction -Times 1 -Exactly -ParameterFilter {
            $Execute -like '*pxw.exe' -and $Argument -eq '--auth=NTLM --verbose'
        }
    }

    It 'keeps scheduled task arguments empty without StartupArguments' {
        # Arrange
        Mock Get-PackageParameters { @{ Startup = $true } }

        # Act
        & (Join-Path $PSScriptRoot 'tools/chocolateyInstall.ps1')

        # Assert
        Should -Invoke New-ScheduledTaskAction -Times 1 -Exactly -ParameterFilter {
            $Execute -like '*pxw.exe' -and -not $PSBoundParameters.ContainsKey('Argument')
        }
    }

    It 'does not create or modify the scheduled task without Startup' {
        # Arrange
        Mock Get-PackageParameters { @{ StartupArguments = '--auth=NTLM' } }

        # Act
        & (Join-Path $PSScriptRoot 'tools/chocolateyInstall.ps1')

        # Assert
        Should -Invoke New-ScheduledTaskAction -Times 0 -Exactly
        Should -Invoke Register-ScheduledTask -Times 0 -Exactly
    }
}
