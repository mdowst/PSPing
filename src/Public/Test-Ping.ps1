function Test-Ping {
    <#
    .SYNOPSIS
    Pings addresses in parallel and reports each result as it arrives.
    .PARAMETER Count
    Number of requests per address (default 1). Alias -n.
    .PARAMETER Continuous
    Repeat until Ctrl+C. Alias -t. Each round starts at least one second apart.
    .EXAMPLE
    Test-Ping 127.0.0.1, ::1 -n 4
    .EXAMPLE
    Test-Ping 127.0.0.1 -t
    .EXAMPLE
    Test-Ping -IPAddress 127.0.0.1, ::1
    .EXAMPLE
    Get-Content addresses.txt | Test-Ping -TimeoutMilliseconds 1000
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
