function Invoke-DnsAddressQuery {
    param([string] $Name, [string] $Type, [ipaddress] $Server)

    # System.Net.Dns cannot select a resolver. Send a single recursive question.
    $recordType = if ($Type -eq 'A') { 1 } else { 28 }
    $ascii = [Globalization.IdnMapping]::new().GetAscii($Name).TrimEnd('.')
    if ($ascii.Length -gt 253) { throw 'DNS name exceeds 253 characters.' }
    $packet = [Collections.Generic.List[byte]]::new()
    $packet.AddRange([BitConverter]::GetBytes([uint16][Security.Cryptography.RandomNumberGenerator]::GetInt32(65536)))
    $packet.AddRange([byte[]](1,0, 0,1, 0,0, 0,0, 0,0))
    foreach ($label in $ascii.Split('.')) {
        if (!$label.Length -or $label.Length -gt 63) { throw 'Invalid DNS label length.' }
        $packet.Add($label.Length)
        $packet.AddRange([Text.Encoding]::ASCII.GetBytes($label))
    }
    $packet.AddRange([byte[]](0, 0,$recordType, 0,1))

    $client = [Net.Sockets.UdpClient]::new($Server.AddressFamily)
    try {
        $client.Client.ReceiveTimeout = 3000
        $client.Connect($Server, 53)
        $null = $client.Send($packet.ToArray(), $packet.Count)
        $endpoint = $null
        $reply = $client.Receive([ref] $endpoint)
    } finally {
        $client.Dispose()
    }
    ConvertFrom-DnsAddressResponse -Reply $reply -Query $packet.ToArray()
}
