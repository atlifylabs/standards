# Refresh only existing Atlify shortcuts that point at the expected program.
# From the workspace, run pwsh -File standards/scripts/windows-icons.ps1 [-Theme Dark]
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('System','Light','Dark')][string]$Theme = 'System',
    [string]$Workspace
)
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Windows shell shortcuts are required' }
$root = if ($Workspace) { (Resolve-Path -LiteralPath $Workspace).Path } else { Split-Path (Split-Path $PSScriptRoot -Parent) -Parent }
if ($Theme -eq 'System') {
    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
    $light = Get-ItemPropertyValue -LiteralPath $key -Name SystemUsesLightTheme -ErrorAction SilentlyContinue
    $Theme = if ($light -eq 0) { 'Dark' } else { 'Light' }
}
$links = @(
    [Environment]::GetFolderPath('Programs')
    [Environment]::GetFolderPath('Desktop')
    (Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar')
)
$shell = New-Object -ComObject WScript.Shell
foreach ($name in 'Skriv','Lytt','Tavle','Ark','Heim') {
    $app = $name.ToLowerInvariant()
    $ui = if ($name -eq 'Tavle') { 'tavle-ui' } else { "$app-desktop" }
    $binary = if ($name -eq 'Tavle') { 'tavle-ui.exe' } else { "$app.exe" }
    $folder = Join-Path $env:LOCALAPPDATA "Programs\$name"
    $program = Join-Path $folder $binary
    if (!(Test-Path -LiteralPath $program -PathType Leaf)) { continue }
    $assets = if ($name -eq 'Heim') { Join-Path $root 'heim\clients\windows\assets' } elseif ($name -eq 'Ark') { Join-Path $root 'ark\assets' } else { Join-Path $root "$app\crates\$ui\assets" }
    $files = @{}
    foreach ($mode in 'Light','Dark') {
        $file = if ($mode -eq 'Light') { "$app.ico" } else { "$app-dark.ico" }
        $from = Join-Path $assets $file
        $to = Join-Path $folder $file
        $files[$mode] = $to
        if (!(Test-Path -LiteralPath $from -PathType Leaf)) { throw "Missing $from" }
        if ($PSCmdlet.ShouldProcess($to,'Refresh launcher icon')) {
            Copy-Item -LiteralPath $from -Destination $to
        }
    }
    foreach ($dir in $links) {
        if (!$dir -or !(Test-Path -LiteralPath $dir)) { continue }
        foreach ($item in Get-ChildItem -LiteralPath $dir -Filter '*.lnk' -File) {
            $link = $shell.CreateShortcut($item.FullName)
            if ($link.TargetPath -ne $program) { continue }
            if ($PSCmdlet.ShouldProcess($item.FullName,"Use $Theme icon")) {
                $link.IconLocation = "$($files[$Theme]),0"
                $link.Save()
                Write-Output "$name $Theme ($($item.Directory.Name))"
            }
        }
    }
}
if (!$WhatIfPreference) {
    Start-Process -WindowStyle Hidden -FilePath "$env:SystemRoot\System32\ie4uinit.exe" -ArgumentList '-show' -ErrorAction SilentlyContinue
}
