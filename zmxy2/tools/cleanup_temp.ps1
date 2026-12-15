$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$rootPrefix = $root.TrimEnd('\') + '\'
function Assert-Inside($path) {
    $full = [IO.Path]::GetFullPath($path)
    if (-not $full.StartsWith($rootPrefix, [StringComparison]::OrdinalIgnoreCase) -or $full.Equals($root, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to touch path outside zmxy2: $full"
    }
    return $full
}

foreach ($rel in @('avdhome', 'work', 'apk\_empty_manifest_dir')) {
    $full = Assert-Inside (Join-Path $root $rel)
    if (Test-Path -LiteralPath $full) {
        Write-Output "Removing $full"
        Remove-Item -LiteralPath $full -Recurse -Force
    }
}

$buildRoot = Assert-Inside (Join-Path $root 'build')
if (Test-Path -LiteralPath $buildRoot) {
    Get-ChildItem -LiteralPath $buildRoot -Directory -Filter 'apk-run-*' | ForEach-Object {
        $full = Assert-Inside $_.FullName
        Write-Output "Removing $full"
        Remove-Item -LiteralPath $full -Recurse -Force
    }
}

$swfBuild = Assert-Inside (Join-Path $root 'build\swf')
if (Test-Path -LiteralPath $swfBuild) {
    Get-ChildItem -LiteralPath $swfBuild -File | Where-Object { $_.Name -ne 'main_patched.swf' } | ForEach-Object {
        $full = Assert-Inside $_.FullName
        Remove-Item -LiteralPath $full -Force
    }
}
Write-Output 'Temporary build/test directories cleaned.'
