---
document type: cmdlet
external help file: PSPing-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSPing
ms.date: 12/22/2026
PlatyPS schema version: 2024-05-01
title: Test-AdapterAddress
---

# Test-AdapterAddress

## SYNOPSIS

Pings the default gateways and DNS servers configured on each network adapter.

## SYNTAX

### __AllParameterSets

```
Test-AdapterAddress [[-TimeoutMilliseconds] <int>] [<CommonParameters>]
```

## DESCRIPTION

Test-AdapterAddress reads all network adapters reported by the operating system.
For each adapter, it uses Test-Ping to test each distinct address once.
If the
same address serves as both gateway and DNS server, its result appears in both
groups.
Adapters without configured targets are included with empty result arrays.

## EXAMPLES

### EXAMPLE 1

```powershell
Test-AdapterAddress
```

Displays separate gateway and DNS result tables for each adapter.

### EXAMPLE 2

```powershell
Test-AdapterAddress -TimeoutMilliseconds 500
```

Waits up to half a second for each reply.

### EXAMPLE 3

```powershell
(Test-AdapterAddress).DnsResults | Where-Object Status -NE 'Success'
```

Lists DNS server ping results that did not receive a successful reply.

## PARAMETERS

### -TimeoutMilliseconds

Time to wait for each ICMP reply in milliseconds.
The default is 2000.
Valid values range from 1 to 2147483647.
This limit applies to each request
individually.

```yaml
Type: System.Int32
DefaultValue: 2000
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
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

### None
This command does not accept pipeline input.


## OUTPUTS

### PSPing.AdapterAddressResult
One object per adapter with InterfaceAlias


## NOTES

Windows uses Get-NetIPConfiguration.
Linux uses .NET network interfaces and
may report the same system DNS servers on multiple interfaces.
The operating system selects the route for each request,
so the adapter grouping identifies where the address was configured.
A successful ping confirms an ICMP reply.
Use Test-DNSLookup to check DNS
resolution.


## RELATED LINKS

- [Test-Ping]()
- [Test-DNSLookup]()
- [Get-NetIPConfiguration]()
