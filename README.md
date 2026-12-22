# PSPing

PSPing is a PowerShell module that provides tools for network diagnostics and performance testing, including ping and DNS lookup functionality. It works on both Windows and Linux.

## Quick Links

* [Installation](#installation)
* [Get Started](#get-started)
* [Ping multiple addresses](#ping-multiple-addresses)
* [Check your network adapters](#check-your-network-adapters)
* [Compare DNS answers](#compare-dns-answers)
* [Command Reference](#command-reference)

---

## Installation

Use **PowerShell 7 or later** (`pwsh`). 

### From the PowerShell Gallery

Install [PSPing](https://www.powershellgallery.com/packages/PSPing) from the PowerShell Gallery.

```powershell
Install-Module -Name PSPing -Repository PSGallery -Scope CurrentUser
Import-Module PSPing
```

### From source

To try the latest changes, clone the repository and import the module directly into your current session. No build step is required.

```powershell
git clone https://github.com/mdowst/PSPing.git
Set-Location PSPing
Import-Module ./src/PSPing.psd1 -Force
```

Verify the import with a ping to your own computer.

```powershell
Test-Ping -IPAddress 127.0.0.1
```

---

## Get Started

### Ping multiple addresses

`Test-Ping` accepts IPv4 and IPv6 addresses. It sends one request per address by default and displays replies as they arrive. Use `-Count` (`-n`) for a fixed number of rounds or `-Continuous` (`-t`) to run until you press **Ctrl+C**.

```powershell
# Send four requests to each address in parallel
Test-Ping -IPAddress 1.1.1.1, 8.8.8.8 -Count 4

# Monitor both addresses until interrupted
Test-Ping 1.1.1.1, 8.8.8.8 -t
```

To test the addresses your system resolved for a domain, pipe them directly into `Test-Ping`.

```powershell
(Test-DNSLookup -Name example.com).Addresses |
    Test-Ping -Count 3 -TimeoutMilliseconds 1000 -ThrottleLimit 4
```

This runs three rounds with up to four simultaneous requests and a one-second timeout per request. The defaults are 16 concurrent requests and a two-second timeout.

> A host or firewall can block ICMP while still allowing DNS or web traffic. A ping timeout alone doesn't establish that a service is down.


### Check your network adapters

`Test-AdapterAddress` finds the default gateways and DNS servers for each adapter and pings them. Run it without arguments to see the results grouped by adapter.

```powershell
Test-AdapterAddress
```

Example output for one adapter

```text
InterfaceAlias : Ethernet
GatewayResults :
    IPAddress Status  ErrorMessage
    --------- ------  ------------
    10.0.0.1  Success
DnsResults     :
    IPAddress   Status   ErrorMessage
    ---------   ------   ------------
    75.75.75.75 Success
    75.75.76.76 TimedOut
```

To see only DNS servers that didn't reply within one second, filter the nested results.

```powershell
(Test-AdapterAddress -TimeoutMilliseconds 1000).DnsResults |
    Where-Object Status -NE 'Success'
```

The operating system chooses the route for each ping. On Linux, the same system DNS servers may appear under several adapters.

### Compare DNS answers

`Test-DNSLookup` asks the system resolver for IPv4 addresses by default. Use `-Type AAAA` to request IPv6 addresses.

```powershell
Test-DNSLookup -Name example.com
Test-DNSLookup -Name example.com -Type AAAA
```

Add `-Popular` to compare the system result with Google (`8.8.8.8`), Cloudflare (`1.1.1.1`), and Quad9 (`9.9.9.9`).

```powershell
Test-DNSLookup -Name example.com -Popular
```

> **Privacy** — `-Popular` sends the name to all three public resolvers. Omit it for internal names.

Each resolver returns one object. `NoData` means the lookup returned no addresses of the requested type. For an `Error` result, use `Format-List *` to see the error message.


---

## Command Reference

| Command | Returns |
| --- | --- |
| [Test-AdapterAddress](Documentation/Test-AdapterAddress.md) | One object per adapter with gateway and DNS ping results |
| [Test-DNSLookup](Documentation/Test-DNSLookup.md) | One object per name and resolver with addresses and lookup status |
| [Test-Ping](Documentation/Test-Ping.md) | One object per request with the IP address, status, round-trip time, and any error message |

For parameter details and more examples, use PowerShell's built-in help.

```powershell
Get-Help Test-AdapterAddress -Full
Get-Help Test-DNSLookup -Examples
Get-Help Test-Ping -Full
```
