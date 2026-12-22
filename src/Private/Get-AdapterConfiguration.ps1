function Get-AdapterConfiguration {
    if ($PSEdition -eq 'Desktop' -or $IsWindows) {
        foreach ($adapter in Get-NetIPConfiguration -All -ErrorAction Stop) {
            [pscustomobject]@{
                InterfaceAlias = $adapter.InterfaceAlias
                InterfaceIndex = $adapter.InterfaceIndex
                Status = $adapter.NetAdapter.Status
                Gateways = @($adapter.IPv4DefaultGateway.NextHop) + @($adapter.IPv6DefaultGateway.NextHop)
                Servers = $adapter.DNSServer.ServerAddresses
            }
        }
        return
    }

    foreach ($adapter in [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
        $properties = $adapter.GetIPProperties()
        $index = if ($adapter.Supports('IPv4')) {
            $properties.GetIPv4Properties().Index
        } else {
            $properties.GetIPv6Properties().Index
        }
        [pscustomobject]@{
            InterfaceAlias = $adapter.Name
            InterfaceIndex = $index
            Status = $adapter.OperationalStatus.ToString()
            Gateways = @($properties.GatewayAddresses | ForEach-Object { $_.Address.ToString() })
            Servers = @($properties.DnsAddresses | ForEach-Object { $_.ToString() })
        }
    }
}
