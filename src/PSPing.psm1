$privateFiles = Get-ChildItem -LiteralPath "$PSScriptRoot/Private" -File -Filter '*.ps1'
$publicFiles = Get-ChildItem -LiteralPath "$PSScriptRoot/Public" -File -Filter '*.ps1'

foreach ($file in (@($privateFiles) + @($publicFiles))) {
    . $file.FullName
}