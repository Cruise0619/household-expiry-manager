param([string]$SdkRoot = "$env:USERPROFILE/.cangjie-sdk/26.0/cangjie/build-tools")
$ErrorActionPreference = 'Continue'
$project = (Resolve-Path "$PSScriptRoot/../..").Path
$out = Join-Path $PSScriptRoot 'out'
New-Item -ItemType Directory -Force $out | Out-Null
$cjc = Join-Path $SdkRoot 'bin/cjc.exe'
$previousPath = $env:PATH
try {
    $env:PATH = (Join-Path $SdkRoot 'runtime/lib/windows_x86_64_cjnative') + ';' + $env:PATH
    & $cjc "$project/library/src/main/cangjie/services/expiration_service.cj" "$project/library/src/main/cangjie/services/medicine_text_parser.cj" "$project/library/src/main/cangjie/services/item_rules.cj" "$PSScriptRoot/parser_test.cj" -o "$out/parser_tests.exe"
    if ($LASTEXITCODE -ne 0) { throw 'OCR parser test compilation failed' }
    & "$out/parser_tests.exe"
    if ($LASTEXITCODE -ne 0) { throw 'OCR parser regression tests failed' }
} finally {
    $env:PATH = $previousPath
}
