$ErrorActionPreference = 'Stop'
$java = 'C:\Program Files\Microsoft\jdk-17.0.21.103-hotspot\bin\java.exe'
# FFDec / JPEXS Free Flash Decompiler: https://github.com/jindrapetrik/jpexs-decompiler (GPL-3.0).
$jar  = 'C:\Users\puxif\Desktop\zmxy\ffdec\ffdec.jar'
$pg   = 'C:\Users\puxif\Desktop\zmxy\flashlib\playerglobal.swc'
$base = 'C:\Users\puxif\Desktop\zmxy'
$out  = "$base\build"
New-Item -ItemType Directory -Force -Path $out | Out-Null

$cur = "$base\src1\main_dec.swf"
$step = 0

function Step($name, $classPath, $asFile) {
  $script:step++
  $dst = "$out\step$step.swf"
  Write-Output "--- step $step : $name ($classPath) ---"
  & $java '-Djna.nosys=true' -Xmx3072m -jar $jar -timeout 300 `
      -config "playerLibLocation=$pg" `
      -replace $script:cur $dst $classPath $asFile 2>&1 | Out-String | Write-Output
  if ($LASTEXITCODE -ne 0) { throw "replace failed at step $step ($name), exit=$LASTEXITCODE" }
  if (-not (Test-Path $dst)) { throw "no output at step $step" }
  $len = (Get-Item $dst).Length
  Write-Output "    -> $dst  $len bytes"
  $script:cur = $dst
}

Step 'GMain'            'GMain'                     "$base\patched\GMain.as"
Step 'MemoryClass'      'storage.MemoryClass'       "$base\patched\storage\MemoryClass.as"
Step 'GameMenu'         'export.GameMenu'           "$base\patched\export\GameMenu.as"
Step 'NightYears'       'export.huodong.NightYears' "$base\patched\export\huodong\NightYears.as"

Copy-Item $cur "$out\main_patched.swf" -Force
Write-Output "DONE -> $out\main_patched.swf  $((Get-Item "$out\main_patched.swf").Length) bytes"
