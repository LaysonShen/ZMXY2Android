$ErrorActionPreference = 'Stop'
$swfDir = $PSScriptRoot
$zmxy2 = Split-Path -Parent $swfDir
$workspace = Split-Path -Parent $zmxy2
$ffdecDir = Join-Path $workspace 'ZMXY1\ffdec'
$jar = Join-Path $ffdecDir 'ffdec.jar'
$pg = Join-Path $workspace 'ZMXY1\flashlib\playerglobal.swc'
$inputSwf = Join-Path $zmxy2 'resources\github\lhl1_dream-maker-jtw2-offline\Data\_start_.swf'
$srcRoot = Join-Path $swfDir 'src'
$pcodeFile = Join-Path $swfDir 'pcode\GMain_saveProcess_nullfix.pcode'
$fallEquipPcode = Join-Path $swfDir 'pcode\BaseMonster_fallEquip.pcode'
$dropAuraPcode = Join-Path $swfDir 'pcode\BaseMonster_dropAura.pcode'
$toolsDir = Join-Path $swfDir 'tools'
$outDir = Join-Path $zmxy2 'build\swf'
$ffcp = "$ffdecDir\ffdec.jar;$ffdecDir\lib\*"

New-Item -ItemType Directory -Force -Path $outDir | Out-Null
if (-not (Test-Path -LiteralPath $jar)) { throw "FFDec not found: $jar" }
if (-not (Test-Path -LiteralPath $pg)) { throw "playerglobal.swc not found: $pg" }
if (-not (Test-Path -LiteralPath $inputSwf)) { throw "base SWF not found: $inputSwf" }
if (-not (Test-Path -LiteralPath $pcodeFile)) { throw "pcode patch not found: $pcodeFile" }
if (-not (Test-Path -LiteralPath $fallEquipPcode)) { throw "pcode patch not found: $fallEquipPcode" }
if (-not (Test-Path -LiteralPath $dropAuraPcode)) { throw "pcode patch not found: $dropAuraPcode" }

# Compile the small FFDec API helpers used for body discovery and metadata restoration.
& javac -encoding UTF-8 -classpath $ffcp -d $toolsDir `
    (Join-Path $toolsDir 'FindBody.java') (Join-Path $toolsDir 'InspectBody.java') `
    (Join-Path $toolsDir 'RestoreBodyMetadata.java')
if ($LASTEXITCODE -ne 0) { throw 'javac failed for FFDec helper tools' }

# 1. Replace the AS3 classes whose logic is modified for the Android port.
#    GMain is intentionally NOT replaced as a whole: FFDec's recompiler breaks its
#    original Timer closures (AVM2 VerifyError #1031).  It is patched below at the
#    saveProcess method-body level, leaving all other methods byte-for-byte intact.
$steps = @(
    @('config.Config',           'config\Config.as'),
    @('export.hero.Role1',       'export\hero\Role1.as'),
    @('export.hero.Role2',       'export\hero\Role2.as'),
    @('export.hero.Role2Shadow', 'export\hero\Role2Shadow.as'),
    @('export.hero.Role3',       'export\hero\Role3.as'),
    @('export.SelectPLace',      'export\SelectPLace.as'),
    @('my.MainGame',             'my\MainGame.as'),
    @('export.RoleInfo',         'export\RoleInfo.as'),
    @('export.pack.ShowObj',     'export\pack\ShowObj.as'),
    @('export.pack.AttributeCon','export\pack\AttributeCon.as'),
    @('export.pack.BackPack',    'export\pack\BackPack.as')
)

$cur = $inputSwf
$n = 0
foreach ($st in $steps) {
    $n++
    $out = Join-Path $outDir ("classes{0:D2}_{1}.swf" -f $n, ($st[0] -replace '.*\.', ''))
    $src = Join-Path $srcRoot $st[1]
    if (-not (Test-Path -LiteralPath $src)) { throw "source missing: $src" }
    Write-Output "--- class step $n : $($st[0]) ---"
    & java '-Djna.nosys=true' -Xmx3072m -jar $jar -timeout 300 `
        -config "playerLibLocation=$pg" -replace $cur $out $st[0] $src 2>&1 | Select-Object -Last 6
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $out)) {
        throw "FFDec replace failed at step $n ($($st[0]))"
    }
    $cur = $out
}
$baseSwf = Join-Path $outDir 'base_classes.swf'
Copy-Item -LiteralPath $cur -Destination $baseSwf -Force

# 2. Query the CURRENT method-body index: replacing earlier classes changes it.
$findOut = (& java -classpath "$toolsDir;$ffcp" FindBody GMain saveProcess $baseSwf | Out-String)
Write-Output $findOut.Trim()
$m = [regex]::Match($findOut, 'saveProcessBody=(\d+)')
if (-not $m.Success -or [int]$m.Groups[1].Value -lt 0) { throw 'Could not locate GMain.saveProcess body' }
$bodyIndex = [int]$m.Groups[1].Value
Write-Output "GMain.saveProcess body index = $bodyIndex"

# 3. Patch only saveProcess's null check: if(this.gc.saveInter != null && param1.ret != null).
$rawSwf = Join-Path $outDir 'gmain_raw.swf'
& java '-Djna.nosys=true' -Xmx3072m -jar $jar -timeout 300 `
    -config "playerLibLocation=$pg" -replace $baseSwf $rawSwf GMain $pcodeFile $bodyIndex 2>&1 | Select-Object -Last 6
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $rawSwf)) { throw 'FFDec pcode replace failed' }

# 4. PCode import clears method name/flags/body slot traits. Restore them from base.
$final = Join-Path $outDir 'main_patched.swf'
& java -classpath "$toolsDir;$ffcp" RestoreBodyMetadata GMain saveProcess $baseSwf $rawSwf $final
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $final)) { throw 'metadata restore failed' }
& java -classpath "$toolsDir;$ffcp" InspectBody GMain saveProcess $final

# 5. Patch only BaseMonster fallEquip/dropAura method bodies. Replacing the whole
#    class would rebuild its original Tween closure and is avoided deliberately.
$cur = $final
$basePatches = @(
    @('fallEquip', $fallEquipPcode),
    @('dropAura',  $dropAuraPcode)
)
foreach ($patch in $basePatches) {
    $method = $patch[0]
    $pcode = $patch[1]
    $findOut = (& java -classpath "$toolsDir;$ffcp" FindBody base.BaseMonster $method $cur | Out-String)
    $match = [regex]::Match($findOut, ($method + 'Body=(\d+)'))
    if (-not $match.Success) { throw "Could not locate base.BaseMonster.$method body" }
    $body = [int]$match.Groups[1].Value
    $raw = Join-Path $outDir ("base_monster_{0}_raw.swf" -f $method)
    $restored = Join-Path $outDir ("base_monster_{0}_restored.swf" -f $method)
    Write-Output "BaseMonster.$method body index = $body"
    & java '-Djna.nosys=true' -Xmx3072m -jar $jar -timeout 300 -config "playerLibLocation=$pg" -replace $cur $raw base.BaseMonster $pcode $body 2>&1 | Select-Object -Last 6
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $raw)) {
        throw "FFDec pcode replace failed for base.BaseMonster.$method"
    }
    & java -classpath "$toolsDir;$ffcp" RestoreBodyMetadata base.BaseMonster $method $baseSwf $raw $restored
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $restored)) {
        throw "metadata restore failed for base.BaseMonster.$method"
    }
    Copy-Item -LiteralPath $restored -Destination $final -Force
    $cur = $final
    & java -classpath "$toolsDir;$ffcp" InspectBody base.BaseMonster $method $final
}

Write-Output "Built $final ($((Get-Item -LiteralPath $final).Length) bytes)"
Write-Output "SHA-256 $((Get-FileHash -Algorithm SHA256 -LiteralPath $final).Hash)"
