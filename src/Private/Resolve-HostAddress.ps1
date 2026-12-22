function Resolve-HostAddress {
    [CmdletBinding()]
    param([string] $Name, [string] $Type, [string] $Server)

    if ($PSEdition -eq 'Desktop' -or $IsWindows) {
        $query = @{ Name = $Name; Type = $Type; DnsOnly = $true; ErrorAction = 'Stop' }
        if ($Server) {
            $query.Server = $Server
            $query.NoHostsFile = $true
        }
        Resolve-DnsName @query
        return
    }

    if ($Server) {
        Invoke-DnsAddressQuery -Name $Name -Type $Type -Server $Server
        return
    }

    $family = if ($Type -eq 'A') { 'InterNetwork' } else { 'InterNetworkV6' }
    foreach ($address in [System.Net.Dns]::GetHostAddresses($Name)) {
        if ($address.AddressFamily -eq $family) {
            [pscustomobject]@{ IPAddress = $address.ToString() }
        }
    }
}
