function Test-DNSLookup {
    <#
    .SYNOPSIS
    Looks up IPv4 or IPv6 addresses using system DNS and optional public resolvers.

    .DESCRIPTION
    Test-DNSLookup queries each name using the system DNS
    configuration first. With Popular, it then queries three public resolvers
    individually and skips the hosts file for those queries. Each result contains
    the distinct addresses returned by one resolver. A failed query produces an
    error result and processing continues with the next resolver.

    .PARAMETER Name
    The DNS name to resolve. Supply one name directly or pipe multiple names
    as individual strings.

    .PARAMETER Popular
    Also queries Google (8.8.8.8), Cloudflare (1.1.1.1), and Quad9 (9.9.9.9).
    This sends the requested name to third parties. Avoid using it for private names.

    .PARAMETER Type
    The DNS record type. Use A for IPv4 addresses (the default) or AAAA for IPv6.

    .EXAMPLE
    PS> Test-DNSLookup -Name 'example.com'

    Looks up IPv4 addresses using the system DNS configuration.

    .EXAMPLE
    PS> Test-DNSLookup -Name 'example.com' -Popular

    Compares the default IPv4 lookup with the three public resolvers.

    .EXAMPLE
    PS> Test-DNSLookup -Name 'example.com' -Type AAAA

    Requests IPv6 addresses from the system resolver.

    .EXAMPLE
    PS> Test-DNSLookup -Name 'example.com' -Type AAAA -Popular

    Compares IPv6 answers across all four resolvers.

    .EXAMPLE
    PS> 'example.com','example.org' | Test-DNSLookup -Type A | Select-Object Name, Addresses

    Looks up two names and includes each name alongside its IPv4 addresses.

    .INPUTS
    System.String
    You can pipe DNS names to this command.

    .OUTPUTS
    PSPing.DNSLookupResult
    One object per name and resolver with Name, Resolver, Server, Type, Addresses,
    Status, and ErrorMessage. Server is empty for the default lookup. Status is
    Success when addresses are present, NoData when the query returns no addresses,
    or Error when the query throws an exception.

    .NOTES
    Windows uses Resolve-DnsName. Linux uses the system resolver for the default
    lookup and sends public queries directly to port 53.
    Use Format-List * to inspect the name, record type,
    and error details omitted from the default table.

    .LINK
    Resolve-DnsName

    .LINK
    Test-Ping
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
            $query = @{ Name = $Name; Type = $Type; ErrorAction = 'Stop' }
            if ($resolver.Value) {
                $query.Server = $resolver.Value
            }

            $addresses = @()
            $detail = $null
            try {
                $addresses = @(Resolve-HostAddress @query |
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
