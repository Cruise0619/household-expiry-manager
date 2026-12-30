param(
    [Parameter(Mandatory = $true)][string]$SourceDirectory,
    [string]$HdcPath = 'D:/Program Files/DevEco Studio/sdk/default/openharmony/toolchains/hdc.exe',
    [int]$UserId = 100
)
$ErrorActionPreference = 'Stop'
if (!(Test-Path -LiteralPath $HdcPath -PathType Leaf)) { throw 'hdc not found; specify -HdcPath.' }
if (!(Test-Path -LiteralPath $SourceDirectory -PathType Container)) { throw 'Photo directory does not exist.' }
$photos = @(Get-ChildItem -LiteralPath $SourceDirectory -File | Where-Object { $_.Extension.ToLowerInvariant() -in @('.jpg', '.jpeg', '.png') })
if ($photos.Count -eq 0) { throw 'No JPG, JPEG or PNG photos found.' }
$bundle = 'com.cangjiecup.expirykeeper'
$destination = '/data/storage/el2/base/haps/entry/files/imported_photos'
function Invoke-HdcChecked([string[]]$Arguments) {
    $result = & $HdcPath @Arguments 2>&1
    if ($LASTEXITCODE -ne 0 -or ($result -join "`n") -match '(?i)\[fail\]|permission denied|no such file|not found|error:') {
        throw ($result -join "`n")
    }
}
Invoke-HdcChecked -Arguments @('shell', '-b', $bundle, "mkdir -p /mnt/debug/$UserId/debug_hap/$bundle$destination")
foreach ($photo in $photos) {
    # Stable content names avoid shell quoting issues and duplicate imports.
    $name = (Get-FileHash -LiteralPath $photo.FullName -Algorithm SHA256).Hash.ToLowerInvariant() + $photo.Extension.ToLowerInvariant()
    Invoke-HdcChecked -Arguments @('file', 'send', '-b', $bundle, $photo.FullName, "$destination/$name")
}
Write-Output "Imported $($photos.Count) photos. Open Local Photos (medicine OCR) or Profile > 从本机已导入照片选择 (avatar) and tap 刷新照片."
