param(
  [Parameter(Mandatory = $true)][string]$HtmlPath,
  [Parameter(Mandatory = $true)][string]$IconPath,
  [Parameter(Mandatory = $true)][string]$ShortcutPath
)

$ErrorActionPreference = 'Stop'
$htmlFull = [System.IO.Path]::GetFullPath($HtmlPath)
$iconFull = [System.IO.Path]::GetFullPath($IconPath)
$shortcutFull = [System.IO.Path]::GetFullPath($ShortcutPath)

if (-not [System.IO.File]::Exists($htmlFull)) { throw "HTML file not found: $htmlFull" }
if (-not [System.IO.File]::Exists($iconFull)) { throw "Icon file not found: $iconFull" }
[System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($shortcutFull)) | Out-Null

$shell = New-Object -ComObject WScript.Shell
$temporaryShortcut = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), ('thumb-desk-' + [Guid]::NewGuid().ToString('N') + '.lnk'))
$shortcut = $shell.CreateShortcut($temporaryShortcut)
$shortcut.TargetPath = [System.IO.Path]::Combine($env:WINDIR, 'explorer.exe')
$shortcut.Arguments = '"' + $htmlFull + '"'
$shortcut.WorkingDirectory = [System.IO.Path]::GetDirectoryName($htmlFull)
$shortcut.IconLocation = $iconFull + ',0'
$shortcut.Description = 'Mở Thumb Desk Local'
try {
  $shortcut.Save()
  [System.IO.File]::Copy($temporaryShortcut, $shortcutFull, $true)
}
finally {
  if ([System.IO.File]::Exists($temporaryShortcut)) { [System.IO.File]::Delete($temporaryShortcut) }
}

Write-Output "Created shortcut: $shortcutFull"
Write-Output "Target: $($shortcut.TargetPath)"
Write-Output "Arguments: $($shortcut.Arguments)"
Write-Output "Icon: $($shortcut.IconLocation)"
