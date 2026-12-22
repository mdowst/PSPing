# Pester tests for Test-Ping
BeforeAll { . "$PSScriptRoot/BeforeAll.ps1" }

Describe 'Test-Ping' {
    It 'returns a successful result for each loopback address' {
        $results = @(Test-Ping 127.0.0.1,::1)
        $results.Count | Should -Be 2
        $results.IPAddress | Should -Contain '127.0.0.1'
        $results.IPAddress | Should -Contain '::1'
        foreach ($result in $results) {
            $result.Status | Should -Be 'Success'
            $result.RoundtripTimeMs | Should -BeGreaterOrEqual 0
        }
    }

    It 'preserves repeated pipeline inputs' {
        @('127.0.0.1', '127.0.0.1' | Test-Ping -ThrottleLimit 1).Count | Should -Be 2
    }

    It 'rejects invalid addresses' {
        { Test-Ping 'invalid' } | Should -Throw
    }
}

Describe 'Repeated pings' {
    It 'sends the requested count to each address' {
        $results = @(Test-Ping 127.0.0.1,::1 -n 2 -ThrottleLimit 1)
        $results.Count | Should -Be 4
        foreach ($address in '127.0.0.1', '::1') {
            @($results | Where-Object IPAddress -EQ $address).Count | Should -Be 2
        }
    }

    It 'streams continuous results until the caller stops the pipeline' {
        $results = @(Test-Ping 127.0.0.1,::1 -t -ThrottleLimit 1 | Select-Object -First 3)
        $results.Count | Should -Be 3
        $results.IPAddress | Should -Contain '::1'
        $results.IPAddress | Should -Contain '127.0.0.1'
    }

    It 'rejects zero and conflicting modes' {
        { Test-Ping 127.0.0.1 -Count 0 } | Should -Throw
        { Test-Ping 127.0.0.1 -Count 1 -Continuous } | Should -Throw
    }
}
