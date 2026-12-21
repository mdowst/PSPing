function Test-DNSLookup {
    <#
    .SYNOPSIS
    Resolves a name with Windows DNS and optionally compares public resolvers.
    .PARAMETER Popular
    Also sends the name to Google, Cloudflare, and Quad9. Avoid private names.
    .PARAMETER Type
    Request IPv4 (A, default) or IPv6 (AAAA) addresses.
    .EXAMPLE
    Test-DNSLookup example.com -Popular
    .EXAMPLE
    Test-DNSLookup example.com -Type AAAA
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        [string] $Name,

        [switch] $Popular,

        [ValidateSet('A', 'AAAA')]
        [string] $Type = 'A'
    )

    begin {
        $resolvers = [ordered]@{ Default = $null }
        if ($Popular) {
            $resolvers['Google'] = '8.8.8.8'
            $resolvers['Cloudflare'] = '1.1.1.1'
            $resolvers['Quad9'] = '9.9.9.9'
        }
    }
    process {
        foreach ($resolver in $resolvers.GetEnumerator()) {
            $query = @{ Name = $Name; Type = $Type; DnsOnly = $true; ErrorAction = 'Stop' }
            if ($resolver.Value) {
                $query.Server = $resolver.Value
                $query.NoHostsFile = $true
            }

            $addresses = @()
            $detail = $null
            try {
                $addresses = @(Resolve-DnsName @query |
                    Where-Object { $_.IPAddress } |
                    Select-Object -ExpandProperty IPAddress -Unique)
                $status = if ($addresses.Count) { 'Success' } else { 'NoData' }
            }
            catch {
                $status = 'Error'
                $detail = $_.Exception.Message
            }

            [pscustomobject]@{
                PSTypeName   = 'PSPing.DNSLookupResult'
                Name         = $Name
                Resolver     = $resolver.Key
                Server       = $resolver.Value
                Type         = $Type
                Addresses    = $addresses
                Status       = $status
                ErrorMessage = $detail
            }
        }
    }
}
