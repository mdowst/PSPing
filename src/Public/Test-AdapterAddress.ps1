function Test-AdapterAddress {
    <#
    .SYNOPSIS
    Pings the default gateways and DNS servers configured on each Windows adapter.

    .DESCRIPTION
    Test-AdapterAddress reads all adapters reported by Get-NetIPConfiguration -All.
    For each adapter, it uses Test-Ping to test each distinct address once. If the
    same address serves as both gateway and DNS server, its result appears in both
    groups. Adapters without configured targets are included with empty result arrays.

    .PARAMETER TimeoutMilliseconds
    Time to wait for each ICMP reply in milliseconds. The default is 2000.
    Valid values range from 1 to 2147483647. This limit applies to each request
    individually.

    .EXAMPLE
    PS> Test-AdapterAddress

    Displays separate gateway and DNS result tables for each adapter.

    .EXAMPLE
    PS> Test-AdapterAddress -TimeoutMilliseconds 500

    Waits up to half a second for each reply.

    .EXAMPLE
    PS> (Test-AdapterAddress).DnsResults | Where-Object Status -NE 'Success'

    Lists DNS server ping results that did not receive a successful reply.

    .INPUTS
    None
    This command does not accept pipeline input.

    .OUTPUTS
    PSPing.AdapterAddressResult
    One object per adapter with InterfaceAlias, InterfaceIndex, Status,
    GatewayResults, and DnsResults. Status describes the adapter connection.
    Each entry in the two result arrays contains IPAddress, Status,
    RoundtripTimeMs, and ErrorMessage from Test-Ping.

    .NOTES
    Requires Get-NetIPConfiguration. Windows selects the route for each request,
    so the adapter grouping identifies where the address was configured.
    A successful ping confirms an ICMP reply. Use Test-DNSLookup to check DNS
    resolution.

    .LINK
    Test-Ping

    .LINK
    Test-DNSLookup

    .LINK
    Get-NetIPConfiguration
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
