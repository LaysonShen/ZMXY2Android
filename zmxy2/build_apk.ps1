param([switch]$RebuildSwf)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$apk = Join-Path $root 'apk'
$buildRoot = Join-Path $root 'build'
$bt = 'C:\Android\Sdk\build-tools\34.0.0'
$aj = 'C:\Android\Sdk\platforms\android-34\android.jar'

$javacExe = (Get-Command javac.exe).Source
$javaHome = Split-Path -Parent (Split-Path -Parent $javacExe)
$env:JAVA_HOME = $javaHome
$env:PATH = "$javaHome\bin;$bt;$env:PATH"

$aapt2 = Join-Path $bt 'aapt2.exe'
$zipalign = Join-Path $bt 'zipalign.exe'
$apksigner = Join-Path $bt 'apksigner.bat'
$d8 = Join-Path $bt 'd8.bat'
$keytool = Join-Path $javaHome 'bin\keytool.exe'

foreach ($p in @($aapt2, $zipalign, $apksigner, $d8, $keytool, $aj)) {
    if (-not (Test-Path -LiteralPath $p)) { throw "Required build tool not found: $p" }
}

# Rebuild the patched SWF when missing or when asked.
$swf = Join-Path $buildRoot 'swf\main_patched.swf'
$swfScript = Join-Path $root 'swf\build_swf.ps1'
if ($RebuildSwf -or -not (Test-Path -LiteralPath $swf)) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File $swfScript
    if ($LASTEXITCODE -ne 0) { throw 'build_swf.ps1 failed' }
}
Copy-Item -LiteralPath $swf -Destination (Join-Path $apk 'assets\game\main.swf') -Force
Write-Output "main.swf <- $((Get-Item -LiteralPath $swf).Length) bytes"

# Unique working directory avoids any recursive delete of previous build output.
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$run = Join-Path $buildRoot ("apk-run-$stamp-$PID")
$gen = Join-Path $run 'gen'
$classes = Join-Path $run 'classes'
$dexout = Join-Path $run 'dex'
foreach ($d in @($run, $gen, $classes, $dexout)) {
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}
$reszip = Join-Path $run 'res.zip'
$resapk = Join-Path $run 'res.apk'
$unaligned = Join-Path $run 'zmxy2_unaligned.apk'
$aligned = Join-Path $run 'zmxy2_aligned.apk'
$final = Join-Path $buildRoot 'zmxy2.apk'
$ks = Join-Path $buildRoot 'zmxy2.keystore'

Write-Output '== 1. aapt2 compile =='
& $aapt2 compile --dir (Join-Path $apk 'res') -o $reszip
if ($LASTEXITCODE -ne 0) { throw "aapt2 compile failed ($LASTEXITCODE)" }
Write-Output "ok $((Get-Item -LiteralPath $reszip).Length) bytes"

Write-Output '== 2. aapt2 link =='
& $aapt2 link -o $resapk -I $aj `
    --manifest (Join-Path $apk 'AndroidManifest.xml') `
    --java $gen --min-sdk-version 26 --target-sdk-version 34 `
    --auto-add-overlay $reszip
if ($LASTEXITCODE -ne 0) { throw "aapt2 link failed ($LASTEXITCODE)" }
Write-Output "ok $((Get-Item -LiteralPath $resapk).Length) bytes"

Write-Output '== 3. javac =='
$srcs = @()
$srcs += (Get-ChildItem -Recurse -LiteralPath $gen -Filter '*.java' -File | ForEach-Object { $_.FullName })
$srcs += (Get-ChildItem -Recurse -LiteralPath (Join-Path $apk 'src') -Filter '*.java' -File | ForEach-Object { $_.FullName })
& $javacExe -encoding UTF-8 -classpath $aj -d $classes @srcs
if ($LASTEXITCODE -ne 0) { throw "javac failed ($LASTEXITCODE)" }
Write-Output "ok $((Get-ChildItem -Recurse -LiteralPath $classes -Filter '*.class' -File).Count) classes"

Write-Output '== 4. d8 =='
$cls = Get-ChildItem -Recurse -LiteralPath $classes -Filter '*.class' -File | ForEach-Object { $_.FullName }
& $d8 --min-api 26 --lib $aj --output $dexout @cls
if ($LASTEXITCODE -ne 0) { throw "d8 failed ($LASTEXITCODE)" }
Get-ChildItem -LiteralPath $dexout -File | Select-Object Name, Length | Format-Table -AutoSize | Out-String | Write-Output

Write-Output '== 5. package =='
Copy-Item -LiteralPath $resapk -Destination $unaligned -Force
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::Open($unaligned, [System.IO.Compression.ZipArchiveMode]::Update)
function Add-ZipFile($zip, $absPath, $entryName) {
    $entry = $zip.CreateEntry($entryName, [System.IO.Compression.CompressionLevel]::Optimal)
    $es = $entry.Open()
    $fs = [System.IO.File]::OpenRead($absPath)
    try { $fs.CopyTo($es) } finally { $fs.Dispose(); $es.Dispose() }
}
Add-ZipFile $zip (Join-Path $dexout 'classes.dex') 'classes.dex'
$assetRoot = (Resolve-Path -LiteralPath (Join-Path $apk 'assets')).Path
foreach ($f in (Get-ChildItem -Recurse -LiteralPath $assetRoot -File)) {
    $rel = 'assets/' + ($f.FullName.Substring($assetRoot.Length + 1) -replace '\\', '/')
    Add-ZipFile $zip $f.FullName $rel
}
$zip.Dispose()
Write-Output "ok $((Get-Item -LiteralPath $unaligned).Length) bytes"

Write-Output '== 6. zipalign =='
& $zipalign -f -p 4 $unaligned $aligned
if ($LASTEXITCODE -ne 0) { throw "zipalign failed ($LASTEXITCODE)" }

Write-Output '== 7. sign =='
if (-not (Test-Path -LiteralPath $ks)) {
    & $keytool -genkeypair -keystore $ks -storepass zmxy2_1234 -alias zmxy2 -keypass zmxy2_1234 `
        -keyalg RSA -keysize 2048 -validity 10000 `
        -dname 'CN=ZMXY2 Offline, OU=Game, O=ZMXY2, L=NA, S=NA, C=CN' 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'keytool failed' }
}
& $apksigner sign --ks $ks --ks-pass pass:zmxy2_1234 --key-pass pass:zmxy2_1234 `
    --out $final $aligned
if ($LASTEXITCODE -ne 0) { throw "apksigner failed ($LASTEXITCODE)" }

$versioned = Join-Path $root 'zmxy2-v1.0.1-gameplay-sync.apk'
$alias = Join-Path $root 'zmxy2-offline.apk'
Copy-Item -LiteralPath $final -Destination $versioned -Force
Copy-Item -LiteralPath $final -Destination $alias -Force
$sha = (Get-FileHash -Algorithm SHA256 -LiteralPath $versioned).Hash
Write-Output ''
Write-Output "DONE -> $versioned ($((Get-Item -LiteralPath $versioned).Length) bytes)"
Write-Output "ALIAS -> $alias"
Write-Output "SHA-256 $sha"
