param([string]$SdkRoot = "$env:USERPROFILE/.cangjie-sdk/26.0/cangjie/build-tools")
# Navigation tests are pure Cangjie: they compile the navigation contracts,
# the tree-layer implementations, and a fake host/view-model pair.
$ErrorActionPreference = 'Continue'
$project = (Resolve-Path "$PSScriptRoot/../..").Path
$out = Join-Path $PSScriptRoot 'out'
New-Item -ItemType Directory -Force $out | Out-Null
$cjc = Join-Path $SdkRoot 'bin/cjc.exe'
$previousPath = $env:PATH
try {
    $env:PATH = (Join-Path $SdkRoot 'runtime/lib/windows_x86_64_cjnative') + ';' + $env:PATH
    & $cjc "$project/library/src/main/cangjie/navigation/navigation_contracts.cj" --output-type=staticlib -o "$out/navigation_contracts.a"
    if ($LASTEXITCODE -ne 0) { throw 'Navigation contract compilation failed' }
    & $cjc "$project/entry/src/main/cangjie/navigation/view_model_registry.cj" `
        "$project/entry/src/main/cangjie/navigation/root_navigation_service.cj" `
        "$project/entry/src/main/cangjie/navigation/menu_navigation_service.cj" `
        "$project/entry/src/main/cangjie/navigation/content_navigation_service.cj" `
        "$PSScriptRoot/navigation_test.cj" `
        --import-path $out "$out/navigation_contracts.a" -o "$out/navigation_tests.exe"
    if ($LASTEXITCODE -ne 0) { throw 'Navigation test compilation failed' }
    & "$out/navigation_tests.exe"
    if ($LASTEXITCODE -ne 0) { throw 'Navigation tests failed' }
} finally {
    $env:PATH = $previousPath
}
