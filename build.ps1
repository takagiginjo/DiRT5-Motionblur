param(
    [Parameter(Mandatory)][string]$RenoDX,
    [Parameter(Mandatory)][string]$ReShade,
    [Parameter(Mandatory)][string]$NGX,
    [Parameter(Mandatory)][string]$MinHook,
    [string]$Dxc = 'dxc.exe',
    [string]$BuildDir = (Join-Path $PSScriptRoot 'build')
)
$ErrorActionPreference = 'Stop'
$renodxPath = (Resolve-Path -LiteralPath $RenoDX).Path
$reshadePath = (Resolve-Path -LiteralPath $ReShade).Path
$ngxPath = (Resolve-Path -LiteralPath $NGX).Path
$minHookPath = (Resolve-Path -LiteralPath $MinHook).Path
$imguiPath = Join-Path $reshadePath 'deps\imgui'
if (!(Test-Path -LiteralPath (Join-Path $imguiPath 'imgui.h'))) {
    throw 'Initialize the Dear ImGui submodule in the ReShade source tree.'
}
$objectDir = (New-Item -ItemType Directory -Force $BuildDir).FullName
$ngxLib = Join-Path $ngxPath 'lib\Windows_x86_64\x64\nvsdk_ngx_s.lib'
if (!(Test-Path -LiteralPath $ngxLib)) {
    $ngxLib = (Get-ChildItem (Join-Path $ngxPath 'lib\Windows_x86_64') -Recurse -Filter nvsdk_ngx_s.lib | Select-Object -First 1).FullName
}
if (!$ngxLib) { throw 'The NVIDIA NGX static x64 library is required.' }

foreach ($shader in @(@('prepare', 'kPrepareCS', 'cs_6_0'), @('pack', 'kPackCS', 'cs_6_0'), @('motion-id', 'kMotionIdPS', 'ps_6_0'))) {
    & $Dxc -T $shader[2] -E main -WX -Fh "$objectDir\$($shader[0]).inc" -Vn $shader[1] (Join-Path $PSScriptRoot "$($shader[0]).hlsl")
    if ($LASTEXITCODE -ne 0) { throw "DXC failed for $($shader[0]).hlsl." }
}

# Recover native sharpening inputs even when an older workflow is used.
$nativeRef = 'adf8e9647e949a93a710251ef225f610f97ab0a8'
$nativePaths = @('tools/assemble-native.cpp')
foreach ($hash in @('41177900','8507BAFD','984E7E8B','70615BEB')) {
    $nativePaths += "shaders/native/$hash.ll"
    $nativePaths += "shaders/native/$hash.cso"
}
$missing = @($nativePaths | Where-Object { !(Test-Path -LiteralPath (Join-Path $PSScriptRoot $_) -PathType Leaf) })
if ($missing.Count -gt 0) {
    Write-Host 'Restoring native sharpening assets from pinned fix-8 commit...'
    & git -C $PSScriptRoot fetch --no-tags --depth=1 origin $nativeRef
    if ($LASTEXITCODE -ne 0) { throw 'Could not fetch pinned fix-8 commit. Ensure the repository checkout has access to origin.' }
    & git -C $PSScriptRoot restore "--source=$nativeRef" --worktree -- $nativePaths
    if ($LASTEXITCODE -ne 0) { throw 'Could not restore native sharpening source files.' }
}
foreach ($path in $nativePaths) {
    if (!(Test-Path -LiteralPath (Join-Path $PSScriptRoot $path) -PathType Leaf)) { throw "Missing native sharpening input: $path" }
}

$dxcExe = (Get-Command $Dxc -ErrorAction Stop).Source
$dxcDll = Join-Path (Split-Path -Parent $dxcExe) 'dxcompiler.dll'
if (!(Test-Path $dxcDll)) { throw 'dxcompiler.dll is required beside dxc.exe' }
$headerDir = Join-Path $objectDir 'dxc-headers'
New-Item -ItemType Directory -Force $headerDir | Out-Null
$header = Join-Path $headerDir 'dxcapi.h'
if (!(Test-Path $header)) {
    Invoke-WebRequest 'https://raw.githubusercontent.com/microsoft/DirectXShaderCompiler/v1.8.2505.1/include/dxc/dxcapi.h' -OutFile $header
}
$assembler = Join-Path $objectDir 'assemble-native.exe'
& cl.exe /nologo /std:c++20 /EHsc /O2 /MT /DNOMINMAX "/I$headerDir" "/Fo:$objectDir\assemble-native.obj" "/Fe:$assembler" (Join-Path $PSScriptRoot 'tools/assemble-native.cpp')
if ($LASTEXITCODE -ne 0) { throw 'DXIL assembler helper build failed' }
foreach ($hash in @('41177900','8507BAFD','984E7E8B','70615BEB')) {
    & $assembler $dxcDll (Join-Path $PSScriptRoot "shaders/native/$hash.ll") (Join-Path $PSScriptRoot "shaders/native/$hash.cso") (Join-Path $objectDir "native-$hash.inc")
    if ($LASTEXITCODE -ne 0) { throw "DXIL patch validation failed for $hash" }
}

$hookObjects = foreach ($source in @('buffer', 'hook', 'trampoline', 'hde\hde64')) {
    $object = Join-Path $objectDir "$(Split-Path -Leaf $source).obj"
    & cl.exe /nologo /TC /O2 /MT /DNDEBUG "/Fo:$object" /c "$minHookPath\src\$source.c" | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "MinHook build failed for $source.c." }
    $object
}
& cl.exe /nologo /std:c++20 /EHsc /O2 /MT /W4 /WX /DNDEBUG /DWIN32_LEAN_AND_MEAN /DNOMINMAX "/I$reshadePath" "/I$imguiPath" "/I$renodxPath\src" "/I$objectDir" "/I$minHookPath\include" "/external:I$ngxPath\include" /external:W0 "/Fo:$objectDir\addon.obj" /LD (Join-Path $PSScriptRoot 'addon.cpp') $hookObjects $ngxLib d3d12.lib advapi32.lib user32.lib /link /MACHINE:X64 "/OUT:$PSScriptRoot\Dirt5DLSS.addon64" "/IMPLIB:$objectDir\Dirt5DLSS.lib"
if ($LASTEXITCODE -ne 0) { throw "C++ build failed with exit code $LASTEXITCODE." }

