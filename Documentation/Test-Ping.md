---
document type: cmdlet
external help file: PSPing-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSPing
ms.date: 12/22/2026
PlatyPS schema version: 2024-05-01
title: Test-Ping
---

# Test-Ping

## SYNOPSIS

Sends ICMP echo requests to one or more IP addresses in parallel.

## SYNTAX

### Count (Default)

```
Test-Ping [-IPAddress] <ipaddress[]> [-TimeoutMilliseconds <int>] [-Count <int>]
 [-ThrottleLimit <int>] [<CommonParameters>]
```

### Continuous

```
Test-Ping [-IPAddress] <ipaddress[]> [-TimeoutMilliseconds <int>] [-Continuous]
 [-ThrottleLimit <int>] [<CommonParameters>]
```

## DESCRIPTION

Test-Ping collects the input addresses, then sends one request per input entry
in each round.
It writes each result as the request finishes, so the output
order can differ from the input order.
Duplicate addresses are tested separately.

Each round waits for the previous round to finish.
Rounds start at least one
second apart.
Use Count for a fixed number of rounds or Continuous to monitor
the addresses until you press Ctrl+C.

## EXAMPLES

### EXAMPLE 1

```powershell
Test-Ping -IPAddress '127.0.0.1','::1'
```

Tests the IPv4 and IPv6 loopback addresses once each.

### EXAMPLE 2

```powershell
Get-Content -Path .\addresses.txt | Test-Ping -TimeoutMilliseconds 500
```

Reads one address per line and waits up to half a second for each reply.

### EXAMPLE 3

```powershell
Test-Ping -IPAddress '127.0.0.1','::1' -ThrottleLimit 1
```

Tests the two addresses one at a time.

### EXAMPLE 4

```powershell
Test-Ping -IPAddress '127.0.0.1','::1' -TimeoutMilliseconds 750 -ThrottleLimit 2
```

Allows two concurrent requests with a 750 ms timeout per request.

### EXAMPLE 5

```powershell
Test-Ping -IPAddress '127.0.0.1','::1' -Count 4
```

Sends four requests to each address and returns eight results.

### EXAMPLE 6

```powershell
Test-Ping -IPAddress '127.0.0.1','::1' -n 3 -TimeoutMilliseconds 500
```

Uses the Count alias to run three rounds with a shorter timeout.

### EXAMPLE 7

```powershell
Test-Ping -IPAddress '127.0.0.1','::1' -Count 2 -ThrottleLimit 1
```

Runs two rounds, testing one address at a time in each round.

### EXAMPLE 8

```powershell
Test-Ping -IPAddress '127.0.0.1','::1' -Count 3 -TimeoutMilliseconds 1000 -ThrottleLimit 2
```

Runs three rounds with up to two concurrent requests and a one-second timeout.

### EXAMPLE 9

```powershell
Test-Ping -IPAddress '127.0.0.1','::1' -Continuous
```

Monitors both addresses until you press Ctrl+C.

### EXAMPLE 10

```powershell
Test-Ping -IPAddress '127.0.0.1','::1' -t -TimeoutMilliseconds 500
```

Uses the Continuous alias to monitor both addresses with a half-second timeout.

### EXAMPLE 11

```powershell
Test-Ping -IPAddress '127.0.0.1','::1' -Continuous -ThrottleLimit 1
```

Monitors both addresses sequentially and displays each result as it arrives.

### EXAMPLE 12

```powershell
Test-Ping -IPAddress '127.0.0.1','::1' -Continuous -TimeoutMilliseconds 1000 -ThrottleLimit 2 | Select-Object -First 6
```

Stops the pipeline after six results, including any failed requests.

## PARAMETERS

### -Continuous

Repeats rounds until you press Ctrl+C or stop the pipeline.
The alias is -t.
Cannot be combined with Count.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases:
- t
ParameterSets:
- Name: Continuous
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Count

Number of requests per input address.
The default is 1.
Valid values range
from 1 to 2147483647.
The alias is -n.
Cannot be combined with Continuous.

```yaml
Type: System.Int32
DefaultValue: 1
SupportsWildcards: false
Aliases:
- n
ParameterSets:
- Name: Count
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -IPAddress

One or more IPv4 or IPv6 addresses.
Supply an array or pipe addresses to the
command.
Resolve host names first with Test-DNSLookup.

```yaml
Type: System.Net.IPAddress[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ThrottleLimit

Maximum number of concurrent requests in a round.
Accepts 1 through 256.
The default is 16.
Use 1 to test addresses sequentially.

```yaml
Type: System.Int32
DefaultValue: 16
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -TimeoutMilliseconds

Time to wait for each reply in milliseconds.
The default is 2000.
Valid values range from 1 to 2147483647.

```yaml
Type: System.Int32
DefaultValue: 2000
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.Net.IPAddress
You can pipe IP addresses or strings that PowerShell can convert to IP addresses.


### System.Net.IPAddress[]


## OUTPUTS

### System.Management.Automation.PSCustomObject
One object per request with IPAddress


## NOTES

A timeout can mean that the destination or a firewall blocks ICMP traffic.
Use a finite input pipeline because requests begin after all input arrives.


## RELATED LINKS

- [Test-AdapterAddress]()
- [Test-DNSLookup]()
