# Default to the src directory if not set, otherwise use the provided test directory (ex: bin/PSPing)
if ([string]::IsNullOrEmpty($env:PSPING_TEST_DIRECTORY)) {
    $env:PSPING_TEST_DIRECTORY = "$PSScriptRoot/../../src"
}
Set-StrictMode -Version Latest
Get-Module PSPing | Remove-Module -Force
$psd1 = Get-ChildItem -Path $env:PSPING_TEST_DIRECTORY -Recurse -Filter 'PSPing.psd1' | Select-Object -Last 1 -ExpandProperty FullName
Import-Module $psd1 -Force
