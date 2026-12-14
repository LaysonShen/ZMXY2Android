$ErrorActionPreference = 'Stop'
$base = 'C:\Users\puxif\Desktop\zmxy'
$apk  = "$base\apk"
$bt   = 'C:\Android\Sdk\build-tools\34.0.0'
$aj   = 'C:\Android\Sdk\platforms\android-34\android.jar'
$jdk  = 'C:\Program Files\Microsoft\jdk-17.0.21.103-hotspot'

$env:JAVA_HOME = $jdk
$env:PATH = "$jdk\bin;$bt;$env:PATH"

$aapt2      = "$bt\aapt2.exe"
$zipalign   = "$bt\zipalign.exe"
$apksigner  = "$bt\apksigner.bat"
$d8         = "$bt\d8.bat"
$javac      = "$jdk\bin\javac.exe"
$keytool    = "$jdk\bin\keytool.exe"

$b = "$base\build"
$gen    = "$b\gen"
$classes= "$b\classes"
$dexout = "$b\dex"
$reszip = "$b\res.zip"
$resapk = "$b\res.apk"
$unaligned = "$b\zmxy_unaligned.apk"
$aligned   = "$b\zmxy_aligned.apk"
$final     = "$b\zmxy.apk"
$ks         = "$b\zmxy.keystore"

foreach ($d in @($gen, $classes, $dexout)) {
  Remove-Item -Recurse -Force $d -ErrorAction SilentlyContinue
  New-Item -ItemType Directory -Force -Path $d | Out-Null
}
Remove-Item -Force $reszip, $resapk, $unaligned, $aligned, $final -ErrorAction SilentlyContinue

Write-Output '== 1. aapt2 compile =='
& $aapt2 compile --dir "$apk\res" -o $reszip
if ($LASTEXITCODE -ne 0) { throw "aapt2 compile failed ($LASTEXITCODE)" }
Write-Output "ok $((Get-Item $reszip).Length) bytes"

Write-Output '== 2. aapt2 link =='
& $aapt2 link -o $resapk -I $aj `
  --manifest "$apk\AndroidManifest.xml" `
  --java $gen `
  --min-sdk-version 26 --target-sdk-version 34 `
  --auto-add-overlay `
  $reszip
if ($LASTEXITCODE -ne 0) { throw "aapt2 link failed ($LASTEXITCODE)" }
Write-Output "ok $((Get-Item $resapk).Length) bytes"

Write-Output '== 3. javac =='
$srcs = @()
$srcs += (Get-ChildItem -Recurse "$gen" -Filter *.java | ForEach-Object { $_.FullName })
$srcs += (Get-ChildItem -Recurse "$apk\src" -Filter *.java | ForEach-Object { $_.FullName })
& $javac -encoding UTF-8 -classpath $aj -d $classes @srcs
if ($LASTEXITCODE -ne 0) { throw "javac failed ($LASTEXITCODE)" }
Write-Output "ok $((Get-ChildItem -Recurse $classes -Filter *.class).Count) classes"

Write-Output '== 4. d8 =='
$cls = (Get-ChildItem -Recurse $classes -Filter *.class | ForEach-Object { $_.FullName })
& $d8 --min-api 26 --lib $aj --output $dexout @cls
if ($LASTEXITCODE -ne 0) { throw "d8 failed ($LASTEXITCODE)" }
Get-ChildItem $dexout | Select-Object Name, Length | Format-Table -AutoSize | Out-String | Write-Output

Write-Output '== 5. package =='
Copy-Item $resapk $unaligned -Force
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::Open($unaligned, [System.IO.Compression.ZipArchiveMode]::Update)

function Add-ZipFile($zip, $absPath, $entryName) {
  $e = $zip.CreateEntry($entryName, [System.IO.Compression.CompressionLevel]::Optimal)
  $es = $e.Open()
  $fs = [System.IO.File]::OpenRead($absPath)
  $fs.CopyTo($es)
  $fs.Close(); $es.Close()
  Write-Output "   + $entryName"
}

Add-ZipFile $zip "$dexout\classes.dex" 'classes.dex'

# assets must live under assets/ (Android AssetManager only exposes that dir)
# and use forward slashes.
$assetRoot = (Resolve-Path "$apk\assets").Path
foreach ($f in (Get-ChildItem -Recurse -File "$apk\assets")) {
  $rel = 'assets/' + ($f.FullName.Substring($assetRoot.Length + 1) -replace '\\','/')
  Add-ZipFile $zip $f.FullName $rel
}
$zip.Dispose()
Write-Output "ok $((Get-Item $unaligned).Length) bytes"

Write-Output '== 6. zipalign =='
& $zipalign -f -p 4 $unaligned $aligned
if ($LASTEXITCODE -ne 0) { throw "zipalign failed ($LASTEXITCODE)" }

Write-Output '== 7. keystore =='
if (-not (Test-Path $ks)) {
  & $keytool -genkeypair -keystore $ks -storepass zmxy1234 -alias zmxy -keypass zmxy1234 `
    -keyalg RSA -keysize 2048 -validity 10000 `
    -dname 'CN=ZMXY Offline, OU=Game, O=ZMXY, L=NA, S=NA, C=CN' 2>$null | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "keytool failed ($LASTEXITCODE)" }
}

Write-Output '== 8. apksigner =='
& $apksigner sign --ks $ks --ks-pass pass:zmxy1234 --key-pass pass:zmxy1234 `
  --out $final $aligned
if ($LASTEXITCODE -ne 0) { throw "apksigner failed ($LASTEXITCODE)" }

Write-Output ''
Write-Output "DONE -> $final  ($((Get-Item $final).Length) bytes)"
