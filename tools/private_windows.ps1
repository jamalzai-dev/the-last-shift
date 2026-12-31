param(
    [string]$Godot = 'D:\Softwares\godot\Godot_v4.8-stable_win64_console.exe'
)
$ErrorActionPreference = 'Stop'
$repo = (Get-Location).Path
if (!(Test-Path -LiteralPath 'scenes/levels/northline_final_review.tscn')) { throw 'Run at the project root.' }
if ((& $Godot --version) -ne '4.8.stable.official.6b1d9928d') { throw 'Expected Godot 4.8 stable.' }
$stage = Join-Path $repo ('build/rc-' + [guid]::NewGuid().ToString('N'))
$dest = Join-Path $repo 'builds/windows/release_candidate'
if ((Test-Path -LiteralPath $dest) -and (Get-ChildItem -LiteralPath $dest)) {
    $dest = Join-Path $repo ('builds/windows/release_candidate-' + (Get-Date -Format yyyyMMdd-HHmmss))
}
New-Item -ItemType Directory -Force -Path $stage,$dest | Out-Null
foreach ($item in 'scripts','scenes','assets/audio','assets/fonts','assets/items','assets/materials','assets/models','assets/textures') {
    $source = Join-Path $repo $item
    foreach ($file in Get-ChildItem -File -Recurse -LiteralPath $source) {
        $relative = [IO.Path]::GetRelativePath($repo,$file.FullName)
        if ($relative -match '(^|\\)(test_room|utility_room|asset_showcase|test_controls)\.tscn$|test_controls\.gd|\.(blend|md|txt|tmp|mp4|avi|ps1|py)$') { continue }
        $target = Join-Path $stage $relative
        [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target)) | Out-Null
        Copy-Item -LiteralPath $file.FullName -Destination $target
    }
}
Copy-Item -LiteralPath 'default_bus_layout.tres','export_presets.cfg' -Destination $stage
$config = [IO.File]::ReadAllText((Join-Path $repo 'project.godot')).Replace('res://icon.svg','res://assets/textures/northline.svg')
if (!$config.Contains('run/main_scene="res://scenes/levels/northline_final_review.tscn"')) { throw 'Expected the approved RC1 startup scene.' }
$config = $config.Replace('[application]', "[application]`n`nconfig/version=`"1.0.0-rc1`"")
[IO.File]::WriteAllText((Join-Path $stage 'project.godot'),$config)
Write-Output "Stage $stage"
Write-Output "Package $dest"
function Invoke-ReleaseStep([string]$Label,[string[]]$Parameters) {
    $log = Join-Path $stage ($Label+'.log')
    & $Godot --headless @Parameters *> $log
    $result = $LASTEXITCODE
    $problems = Select-String -Path $log -Pattern 'ERROR:|WARNING:'
    if ($problems) { $problems | Select-Object -First 10 | ForEach-Object {Write-Output $_.Line} }
    if ($result -or ($problems | Where-Object Line -Match 'ERROR:')) { throw "Failed $Label. See $log" }
}
Invoke-ReleaseStep 'import' @('--path',$stage,'--import')
Invoke-ReleaseStep 'release' @('--path',$stage,'--export-release','Private Windows',(Join-Path $dest 'The Last Shift.exe'))
$notices = Join-Path $dest 'Notices'
New-Item -ItemType Directory -Path $notices | Out-Null
Invoke-ReleaseStep 'licenses' @('--path',$repo,'--script','res://tools/engine_notices.gd','--',(Join-Path $notices 'Godot.txt'))
Copy-Item -Path 'assets/fonts/*-OFL.txt','assets/fonts/*-LICENSE.md','docs/CC-BY-3.0.txt','art_source/third_party/cesium_man/CC-BY-4.0.txt' -Destination $notices
Copy-Item -LiteralPath 'art_source/third_party/cesium_man/README.md' -Destination (Join-Path $notices 'CesiumMan.md')
Copy-Item -LiteralPath 'art_source/third_party/cesium_man/mark.txt' -Destination (Join-Path $notices 'CesiumMark.txt')
$credits = [IO.File]::ReadAllText((Join-Path $repo 'docs/ASSET_LICENSES.md'))
$credits = $credits -replace '\[([^\]]+)\]\(\.\./[^)]+\)','$1'
$credits = $credits -replace '(?i)\b[A-Z]:\\[^ `]+','local source'
[IO.File]::WriteAllText((Join-Path $notices 'Credits.md'),$credits)
Copy-Item -LiteralPath 'docs/PRIVATE_PLAY.txt' -Destination (Join-Path $dest 'Readme.txt')
$manifest = foreach ($file in Get-ChildItem -File -Recurse -LiteralPath $dest | Sort-Object FullName) {
    $hash = Get-FileHash -Algorithm SHA256 -LiteralPath $file.FullName
    $hash.Hash.ToLowerInvariant() + '  ' + [IO.Path]::GetRelativePath($dest,$file.FullName)
}
$manifest | Set-Content -Encoding ascii -LiteralPath (Join-Path $dest 'SHA256SUMS.txt')
foreach ($entry in $manifest) {
    $hex,$relative = $entry -split '  ',2
    if ((Get-FileHash -LiteralPath (Join-Path $dest $relative) -Algorithm SHA256).Hash -ne $hex) { throw "Verification failed for $relative" }
}
Get-ChildItem -LiteralPath $dest | Select-Object Name,Length
