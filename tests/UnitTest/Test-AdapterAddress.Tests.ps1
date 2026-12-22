# Pester tests for Test-AdapterAddress
BeforeAll { . "$PSScriptRoot/BeforeAll.ps1" }

Describe 'Test-AdapterAddress' {
    It 'groups shared and scoped addresses and retains adapters without targets' {
        Mock Get-NetIPConfiguration -ModuleName PSPing {
            [pscustomobject]@{
                InterfaceAlias = 'Example'
                InterfaceIndex = 7
                NetAdapter = @{ Status = 'Up' }
                IPv4DefaultGateway = @{ NextHop = '192.0.2.1' }
                IPv6DefaultGateway = @{ NextHop = 'fe80::1' }
                DNSServer = @([pscustomobject]@{ ServerAddresses = @('192.0.2.1', '192.0.2.2') })
            }
            [pscustomobject]@{ InterfaceAlias = 'Empty'; InterfaceIndex = 8 }
        }
        Mock Test-Ping -ModuleName PSPing {
            foreach ($ip in $PesterBoundParameters['IPAddress']) {
                [pscustomobject]@{ IPAddress = $ip.ToString(); Status = 'TimedOut' }
            }
        }
        $items = @(Test-AdapterAddress -TimeoutMilliseconds 500)
        $items.Count | Should -Be 2
        $items[0].GatewayResults.IPAddress | Should -Contain 'fe80::1%7'
        $items[0].GatewayResults.IPAddress | Should -Contain '192.0.2.1'
        $items[0].DnsResults.IPAddress | Should -Be @('192.0.2.1', '192.0.2.2')
        $items[1].GatewayResults.Count | Should -Be 0
        $items[1].DnsResults.Count | Should -Be 0
        $display = $items | Out-String -Width 120
        $display | Should -Match 'InterfaceAlias\s+: Example'
        $display | Should -Match 'GatewayResults\s+:\s+IPAddress\s+Status\s+ErrorMessage'
        $display | Should -Match 'DnsResults\s+:\s+IPAddress\s+Status\s+ErrorMessage'
        $display | Should -Match 'DnsResults\s+:\s+\(none\)'
        Should -Invoke Get-NetIPConfiguration -ModuleName PSPing -Times 1 -Exactly -ParameterFilter {
            $PesterBoundParameters['All']
        }
        Should -Invoke Test-Ping -ModuleName PSPing -Times 1 -Exactly -ParameterFilter {
            $PesterBoundParameters['IPAddress'].Count -eq 3 -and
                $PesterBoundParameters['TimeoutMilliseconds'] -eq 500
        }
    }
}
