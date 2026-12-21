Describe 'Module exports' {
    It 'makes private helpers available only inside the module' {
        New-Item -ItemType Directory "$TestDrive/Public", "$TestDrive/Private" | Out-Null
        Copy-Item "$PSScriptRoot/../../src/PSPing.psm1" "$TestDrive/Example.psm1"
        'function Get-InternalValue { 42 }' | Set-Content "$TestDrive/Private/Get-InternalValue.ps1"
        'function Get-PublicValue { Get-InternalValue }' | Set-Content "$TestDrive/Public/Get-PublicValue.ps1"
        $module = Import-Module "$TestDrive/Example.psm1" -PassThru -Scope Local
        Get-PublicValue | Should -Be 42
        $module.ExportedFunctions.Keys | Should -Not -Contain 'Get-InternalValue'
    }
}
