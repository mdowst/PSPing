function Resolve-AdapterAddress {
    param([string[]] $Addresses, [int] $InterfaceIndex)

    foreach ($value in $Addresses) {
        if (-not $value) { continue }
        $ip = [ipaddress] $value
        if ($ip.IsIPv6LinkLocal -and $ip.ScopeId -eq 0) {
            $ip.ScopeId = $InterfaceIndex
        }
        $ip.ToString()
    }
}
