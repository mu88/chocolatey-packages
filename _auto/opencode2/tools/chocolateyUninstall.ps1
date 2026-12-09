$ErrorActionPreference = 'Stop'

$installDir = Join-Path (Get-ToolsLocation) 'OpenCode2'
$executablePath = Join-Path $installDir 'opencode.exe'
$shimMarker = Join-Path $installDir 'opencode-shim.installed'

. (Join-Path $PSScriptRoot 'Stop-OpenCodeProcess.ps1')
Stop-OpenCodeProcess -ExecutablePath $executablePath

Uninstall-BinFile -Name 'opencode2'
if (Test-Path -LiteralPath $shimMarker -PathType Leaf) {
    Uninstall-BinFile -Name 'opencode'
    Remove-Item -LiteralPath $shimMarker
}
if (Test-Path -LiteralPath $executablePath -PathType Leaf) {
    Remove-Item -LiteralPath $executablePath
}
if ((Test-Path -LiteralPath $installDir -PathType Container) -and -not (Get-ChildItem -LiteralPath $installDir -Force)) {
    Remove-Item -LiteralPath $installDir
}
