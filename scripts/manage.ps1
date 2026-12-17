param([ValidateSet('document-craft')][string]$Name='document-craft',
      [ValidateSet('install','verify','update')][string]$Mode='verify')
$ErrorActionPreference='Stop'
$Name='document-craft'
$source=Join-Path $PSScriptRoot "../skills/$Name"
$base=Join-Path $HOME '.agents'
$target=Join-Path $base "skills/$Name"
function Get-SkillDigest($path) {
    $root=(Get-Item -LiteralPath $path).FullName
    if ((Get-Item -LiteralPath $root).Attributes -band [IO.FileAttributes]::ReparsePoint) {throw "Unexpected link: $root"}
    $files=Get-ChildItem -LiteralPath $root -File -Force -Recurse | Sort-Object FullName
    foreach($file in $files){
        if ($file.Attributes -band [IO.FileAttributes]::ReparsePoint) {throw "Unexpected link"}
        $file.FullName.Substring($root.Length)+':'+(Get-FileHash -LiteralPath $file.FullName).Hash
    }
}
$entry=Get-Content "$source/SKILL.md" -Raw -Encoding UTF8
if ($entry -notmatch '(?m)^name: document-craft\s*$' -or !(Test-Path "$source/agents/openai.yaml")) {throw 'Invalid metadata'}
$links=[regex]::Matches($entry,'\]\((references/[^)]+)\)')
foreach($link in $links){if(!(Test-Path -LiteralPath (Join-Path $source $link.Groups[1].Value) -PathType Leaf)){throw "Broken $link"}}
if ($links.Count -lt 14) {throw 'Missing references'}
$expected=Get-SkillDigest $source
function Confirm-SkillCopy($path){
    if (Compare-Object $expected (Get-SkillDigest $path)){throw "File mismatch: $path"}
}
if ($Mode -eq 'verify'){Confirm-SkillCopy $target; Write-Output "Verified $target"; return}
$exists=Test-Path -LiteralPath $target
if ($exists -ne ($Mode -eq 'update')) {throw 'Unexpected target state. Check install/update mode.'}
if ($exists) {
    if ((Get-Item $target).Attributes -band [IO.FileAttributes]::ReparsePoint) {throw 'Unexpected target link'}
    if ((Get-Content "$target/SKILL.md" -Raw) -notmatch '(?m)^name: document-craft\s*$'){throw 'Unrecognized installed skill'}
}
$null=New-Item -ItemType Directory -Force -Path "$base/skills","$base/backups"
$id=[guid]::NewGuid().ToString()
$stage="$base/stage-$id"
$backup="$base/backups/$Name-$id"
Copy-Item -LiteralPath $source -Destination $stage -Recurse
Confirm-SkillCopy $stage
if ($exists){Move-Item -LiteralPath $target -Destination $backup; Write-Output "Backup: $backup"}
try {
    Move-Item -LiteralPath $stage -Destination $target
    $placed=$true
    Confirm-SkillCopy $target
} catch {
    if ($placed){Move-Item -LiteralPath $target -Destination $stage}
    if ($exists){Move-Item -LiteralPath $backup -Destination $target}
    throw
}
Write-Output "Verified $target"
