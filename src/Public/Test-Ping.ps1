function Test-Ping {
    <#
    .SYNOPSIS
    Sends ICMP echo requests to one or more IP addresses in parallel.

    .DESCRIPTION
    Test-Ping collects the input addresses, then sends one request per input entry
    in each round. It writes each result as the request finishes, so the output
    order can differ from the input order. Duplicate addresses are tested separately.

    Each round waits for the previous round to finish. Rounds start at least one
    second apart. Use Count for a fixed number of rounds or Continuous to monitor
    the addresses until you press Ctrl+C.

    .PARAMETER IPAddress
    One or more IPv4 or IPv6 addresses. Supply an array or pipe addresses to the
    command. Resolve host names first with Test-DNSLookup.

    .PARAMETER TimeoutMilliseconds
    Time to wait for each reply in milliseconds. The default is 2000.
    Valid values range from 1 to 2147483647.

    .PARAMETER Count
    Number of requests per input address. The default is 1. Valid values range
    from 1 to 2147483647. The alias is -n. Cannot be combined with Continuous.

    .PARAMETER Continuous
    Repeats rounds until you press Ctrl+C or stop the pipeline. The alias is -t.
    Cannot be combined with Count.

    .PARAMETER ThrottleLimit
    Maximum number of concurrent requests in a round. Accepts 1 through 256.
    The default is 16. Use 1 to test addresses sequentially.

    .EXAMPLE
    PS> Test-Ping -IPAddress '127.0.0.1','::1'

    Tests the IPv4 and IPv6 loopback addresses once each.

    .EXAMPLE
    PS> Get-Content -Path .\addresses.txt | Test-Ping -TimeoutMilliseconds 500

    Reads one address per line and waits up to half a second for each reply.

    .EXAMPLE
    PS> Test-Ping -IPAddress '127.0.0.1','::1' -ThrottleLimit 1

    Tests the two addresses one at a time.

    .EXAMPLE
    PS> Test-Ping -IPAddress '127.0.0.1','::1' -TimeoutMilliseconds 750 -ThrottleLimit 2

    Allows two concurrent requests with a 750 ms timeout per request.

    .EXAMPLE
    PS> Test-Ping -IPAddress '127.0.0.1','::1' -Count 4

    Sends four requests to each address and returns eight results.

    .EXAMPLE
    PS> Test-Ping -IPAddress '127.0.0.1','::1' -n 3 -TimeoutMilliseconds 500

    Uses the Count alias to run three rounds with a shorter timeout.

    .EXAMPLE
    PS> Test-Ping -IPAddress '127.0.0.1','::1' -Count 2 -ThrottleLimit 1

    Runs two rounds, testing one address at a time in each round.

    .EXAMPLE
    PS> Test-Ping -IPAddress '127.0.0.1','::1' -Count 3 -TimeoutMilliseconds 1000 -ThrottleLimit 2

    Runs three rounds with up to two concurrent requests and a one-second timeout.

    .EXAMPLE
    PS> Test-Ping -IPAddress '127.0.0.1','::1' -Continuous

    Monitors both addresses until you press Ctrl+C.

    .EXAMPLE
    PS> Test-Ping -IPAddress '127.0.0.1','::1' -t -TimeoutMilliseconds 500

    Uses the Continuous alias to monitor both addresses with a half-second timeout.

    .EXAMPLE
    PS> Test-Ping -IPAddress '127.0.0.1','::1' -Continuous -ThrottleLimit 1

    Monitors both addresses sequentially and displays each result as it arrives.

    .EXAMPLE
    PS> Test-Ping -IPAddress '127.0.0.1','::1' -Continuous -TimeoutMilliseconds 1000 -ThrottleLimit 2 | Select-Object -First 6

    Stops the pipeline after six results, including any failed requests.

    .INPUTS
    System.Net.IPAddress
    You can pipe IP addresses or strings that PowerShell can convert to IP addresses.

    .OUTPUTS
    System.Management.Automation.PSCustomObject
    One object per request with IPAddress, Status, RoundtripTimeMs, and ErrorMessage.
    RoundtripTimeMs is populated only on success. A request that throws an exception
    has Status set to Error and includes the exception message.

    .NOTES
    A timeout can mean that the destination or a firewall blocks ICMP traffic.
    Use a finite input pipeline because requests begin after all input arrives.

    .LINK
    Test-AdapterAddress

    .LINK
    Test-DNSLookup
    #>
    [CmdletBinding(DefaultParameterSetName = 'Count')]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        [ipaddress[]] $IPAddress,

        [ValidateRange(1, 2147483647)]
        [int] $TimeoutMilliseconds = 2000,

        [Parameter(ParameterSetName = 'Count')]
        [Alias('n')]
        [ValidateRange(1, 2147483647)]
        [int] $Count = 1,

        [Parameter(ParameterSetName = 'Continuous')]
        [Alias('t')]
        [switch] $Continuous,

        [ValidateRange(1, 256)]
        [int] $ThrottleLimit = 16
    )

    begin {
        $addresses = [System.Collections.Generic.List[ipaddress]]::new()
    }
    process {
        $addresses.AddRange($IPAddress)
    }
    end {
        for ($round = 0; $Continuous -or $round -lt $Count; $round++) {
            if ($round -gt 0) {
                $remaining = 1000 - $timer.ElapsedMilliseconds
                if ($remaining -gt 0) {
                    Start-Sleep -Milliseconds $remaining
                }
            }
            $timer = [System.Diagnostics.Stopwatch]::StartNew()
            $addresses | ForEach-Object -ThrottleLimit $ThrottleLimit -Parallel {
                $address = $_
                $ping = [System.Net.NetworkInformation.Ping]::new()
                $latency = $null
                $detail = $null
                try {
                    $reply = $ping.Send($address, $using:TimeoutMilliseconds)
                    $status = $reply.Status.ToString()
                    if ($status -eq 'Success') {
                        $latency = $reply.RoundtripTime
                    }
                }
                catch {
                    $status = 'Error'
                    $detail = $_.Exception.GetBaseException().Message
                }
                finally {
                    $ping.Dispose()
                }

                [pscustomobject]@{
                    IPAddress       = $address.ToString()
                    Status          = $status
                    RoundtripTimeMs = $latency
                    ErrorMessage    = $detail
                }
            }
        }
    }
}
