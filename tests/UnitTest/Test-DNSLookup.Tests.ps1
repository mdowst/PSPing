# Pester tests for Test-DNSLookup
BeforeAll { . "$PSScriptRoot/BeforeAll.ps1" }

Describe 'Test-DNSLookup' {
    BeforeEach {
        Mock Resolve-HostAddress -ModuleName PSPing {
            if ($PesterBoundParameters['Server'] -contains '8.8.8.8') { throw 'Timeout' }
            if ($PesterBoundParameters['Server'] -contains '9.9.9.9') { return }
            [pscustomobject]@{ NameHost = 'alias.example' }
            [pscustomobject]@{ IPAddress = '192.0.2.1' }
            [pscustomobject]@{ IPAddress = '192.0.2.2' }
        }
    }

    It 'displays four default columns while retaining the full result' {
        $lookup = Test-DNSLookup example.com
        $table = $lookup | Out-String -Width 100
        $table | Should -Match '(?m)^Resolver\s+Server\s+Status\s+Addresses\s*$'
        $table | Should -Match '192\.0\.2\.1, 192\.0\.2\.2'
        $lookup.Name | Should -Be 'example.com'
    }

    It 'uses only system DNS by default' {
        $result = @(Test-DNSLookup example.com)
        $result.Count | Should -Be 1
        $result[0].Status | Should -Be 'Success' -Because $result[0].ErrorMessage
        $result[0].Addresses | Should -Be @('192.0.2.1','192.0.2.2')
        Should -Invoke Resolve-HostAddress -ModuleName PSPing -Exactly -Times 1 -ParameterFilter {
            -not $PesterBoundParameters.ContainsKey('Server') -and $Type -eq 'A'
        }
    }

    It 'keeps the default and continues after a public resolver fails' {
        $results = @(Test-DNSLookup example.com -Popular)
        $results.Resolver | Should -Be @('Default','Google','Cloudflare','Quad9')
        $results.Status | Should -Be @('Success','Error','Success','NoData')
        $results[1].ErrorMessage | Should -Match 'Timeout'
        $results[2].Server | Should -Be '1.1.1.1'
    }
}
