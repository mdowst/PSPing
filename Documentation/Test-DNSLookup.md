---
document type: cmdlet
external help file: PSPing-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSPing
ms.date: 12/22/2026
PlatyPS schema version: 2024-05-01
title: Test-DNSLookup
---

# Test-DNSLookup

## SYNOPSIS

Looks up IPv4 or IPv6 addresses using system DNS and optional public resolvers.

## SYNTAX

### __AllParameterSets

```
Test-DNSLookup [-Name] <string> [-Popular] [-Type <string>] [<CommonParameters>]
```

## DESCRIPTION

Test-DNSLookup queries each name using the system DNS
configuration first.
With Popular, it then queries three public resolvers
individually and skips the hosts file for those queries.
Each result contains
the distinct addresses returned by one resolver.
A failed query produces an
error result and processing continues with the next resolver.

## EXAMPLES

### EXAMPLE 1

```powershell
Test-DNSLookup -Name 'example.com'
```

Looks up IPv4 addresses using the system DNS configuration.

### EXAMPLE 2

```powershell
Test-DNSLookup -Name 'example.com' -Popular
```

Compares the default IPv4 lookup with the three public resolvers.

### EXAMPLE 3

```powershell
Test-DNSLookup -Name 'example.com' -Type AAAA
```

Requests IPv6 addresses from the system resolver.

### EXAMPLE 4

```powershell
Test-DNSLookup -Name 'example.com' -Type AAAA -Popular
```

Compares IPv6 answers across all four resolvers.

### EXAMPLE 5

```powershell
'example.com','example.org' | Test-DNSLookup -Type A | Select-Object Name, Addresses
```

Looks up two names and includes each name alongside its IPv4 addresses.

## PARAMETERS

### -Name

The DNS name to resolve.
Supply one name directly or pipe multiple names
as individual strings.

```yaml
Type: System.String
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

### -Popular

Also queries Google (8.8.8.8), Cloudflare (1.1.1.1), and Quad9 (9.9.9.9).
This sends the requested name to third parties.
Avoid using it for private names.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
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

### -Type

The DNS record type.
Use A for IPv4 addresses (the default) or AAAA for IPv6.

```yaml
Type: System.String
DefaultValue: A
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

### System.String
You can pipe DNS names to this command.


### System.String


## OUTPUTS

### PSPing.DNSLookupResult
One object per name and resolver with Name


## NOTES

Windows uses Resolve-DnsName.
Linux uses the system resolver for the default
lookup and sends public queries directly to port 53.
Use Format-List * to inspect the name, record type,
and error details omitted from the default table.


## RELATED LINKS

- [Resolve-DnsName]()
- [Test-Ping]()
