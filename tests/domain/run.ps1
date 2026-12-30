param([string]$SdkRoot = "$env:USERPROFILE/.cangjie-sdk/26.0/cangjie/build-tools")
# Native compiler warnings are written to stderr; keep running and rely on
# $LASTEXITCODE checks below so a benign warning does not abort the test run.
$ErrorActionPreference = 'Continue'
$project = (Resolve-Path "$PSScriptRoot/../..").Path
$out = Join-Path $PSScriptRoot 'out'
New-Item -ItemType Directory -Force $out | Out-Null
$cjc = Join-Path $SdkRoot 'bin/cjc.exe'
$previousPath = $env:PATH
try {
    $env:PATH = (Join-Path $SdkRoot 'runtime/lib/windows_x86_64_cjnative') + ';' + $env:PATH
    & $cjc "$project/library/src/main/cangjie/services/expiration_service.cj" "$project/library/src/main/cangjie/services/item_rules.cj" "$PSScriptRoot/domain_test.cj" -o "$out/domain_tests.exe"
    if ($LASTEXITCODE -ne 0) { throw 'Domain test compilation failed' }
    & "$out/domain_tests.exe"
    if ($LASTEXITCODE -ne 0) { throw 'Domain tests failed' }
    & $cjc "$project/library/src/main/cangjie/services/expiration_service.cj" --output-type=staticlib -o "$out/services.a"
    if ($LASTEXITCODE -ne 0) { throw 'Service compilation failed' }
    & $cjc "$project/library/src/main/cangjie/models/household_item.cj" --output-type=staticlib -o "$out/models.a"
    if ($LASTEXITCODE -ne 0) { throw 'Model compilation failed' }
    & $cjc "$project/library/src/main/cangjie/repositories/i_item_repository.cj" "$PSScriptRoot/repository_test.cj" --import-path $out "$out/services.a" "$out/models.a" -o "$out/repository_tests.exe"
    if ($LASTEXITCODE -ne 0) { throw 'Repository test compilation failed' }
    & "$out/repository_tests.exe"
    if ($LASTEXITCODE -ne 0) { throw 'Repository tests failed' }
} finally {
    $env:PATH = $previousPath
}

