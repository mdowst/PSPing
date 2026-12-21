function Test-AdapterAddress {
    <#
    .SYNOPSIS
    Tests default gateways and DNS servers for each Windows network adapter.
    .DESCRIPTION
    GatewayResults and DnsResults contain Test-Ping objects. A shared address
    is tested once per adapter. Windows chooses the route for each ping.
    Empty arrays indicate that no addresses were reported for that role.
    .EXAMPLE
    Test-AdapterAddress
    .EXAMPLE
    (Test-AdapterAddress).DnsResults
    #>
    [CmdletBinding()]
    param(
        [ValidateRange(1, 2147483647)]
        [int] $TimeoutMilliseconds = 2000
    )

    foreach ($adapter in Get-NetIPConfiguration -All -ErrorAction Stop) {
        $index = $adapter.InterfaceIndex
        $gateways = @($adapter.IPv4DefaultGateway.NextHop) + @($adapter.IPv6DefaultGateway.NextHop)
        $gatewayIPs = @(Resolve-AdapterAddress $gateways $index)
        $dnsIPs = @(Resolve-AdapterAddress $adapter.DNSServer.ServerAddresses $index)
        $unique = @($gatewayIPs + $dnsIPs | Sort-Object -Unique)
        $results = @()
        if ($unique.Count) {
            $results = @(Test-Ping -IPAddress $unique -TimeoutMilliseconds $TimeoutMilliseconds)
        }

        [pscustomobject]@{
            PSTypeName     = 'PSPing.AdapterAddressResult'
            InterfaceAlias = $adapter.InterfaceAlias
            InterfaceIndex = $index
            Status         = $adapter.NetAdapter.Status
            GatewayResults = @($results | Where-Object IPAddress -In $gatewayIPs)
            DnsResults     = @($results | Where-Object IPAddress -In $dnsIPs)
        }
    }
}
