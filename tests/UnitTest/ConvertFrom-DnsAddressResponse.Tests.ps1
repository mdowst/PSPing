BeforeAll { . "$PSScriptRoot/BeforeAll.ps1" }

Describe 'ConvertFrom-DnsAddressResponse' {
    BeforeEach {
        $parser = & (Get-Module PSPing) { Get-Command ConvertFrom-DnsAddressResponse }
        # A query for example.com and a compressed answer pointing at its name.
        $query = [byte[]](1,2,1,0,0,1,0,0,0,0,0,0,7,101,120,97,109,112,108,101,3,99,111,109,0,0,1,0,1)
        $reply = $query + @(192,12,0,1,0,1,0,0,0,60,0,4,192,0,2,1)
        $reply[2] = 129
        $reply[7] = 1
    }

    It 'reads an IPv4 answer' {
        (& $parser $reply $query).IPAddress | Should -Be '192.0.2.1'
    }

    It 'reads an IPv6 answer' {
        $query[26] = $reply[26] = $reply[32] = 28
        $reply[40] = 16
        $reply = $reply[0..40] + ([ipaddress]'2001:db8::1').GetAddressBytes()
        (& $parser $reply $query).IPAddress | Should -Be '2001:db8::1'
    }

    It 'rejects mismatched and incomplete responses' {
        { & $parser $reply[0..42] $query } | Should -Throw '*Incomplete*'
        $reply[0] = 0
        { & $parser $reply $query } | Should -Throw '*header*'
    }
}
