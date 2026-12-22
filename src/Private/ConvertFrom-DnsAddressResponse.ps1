function ConvertFrom-DnsAddressResponse {
    param([byte[]] $Reply, [byte[]] $Query)

    if ($Reply.Length -lt 12 -or $Reply[0] -ne $Query[0] -or $Reply[1] -ne $Query[1] -or
        ($Reply[2] -band 0xF8) -ne 0x80) { throw 'Invalid DNS response header.' }
    if ($Reply[2] -band 2) { throw 'The DNS server truncated the UDP response.' }
    $rcode = $Reply[3] -band 15
    if ($rcode) { throw "DNS server returned response code $rcode." }
    if ($Reply[4] -or $Reply[5] -ne 1 -or $Reply.Length -lt $Query.Length -or
        ![Linq.Enumerable]::SequenceEqual([byte[]]$Reply[12..($Query.Length-1)], [byte[]]$Query[12..($Query.Length-1)])) {
        throw 'The DNS response question does not match the request.'
    }

    $offset = $Query.Length
    $count = 256 * $Reply[6] + $Reply[7]
    $type = $Query[-3]
    $size = if ($type -eq 1) { 4 } else { 16 }
    for ($i = 0; $i -lt $count; $i++) {
        # Skip the owner name. A compression pointer terminates the name.
        while ($offset -lt $Reply.Length) {
            $length = $Reply[$offset++]
            if (!$length) { break }
            if ($length -ge 192) { $offset++; break }
            if ($length -gt 63) { throw 'Invalid DNS answer label.' }
            $offset += $length
        }
        if ($offset + 10 -gt $Reply.Length) { throw 'Incomplete DNS answer header.' }
        $answerType = 256 * $Reply[$offset] + $Reply[$offset+1]
        $class = 256 * $Reply[$offset+2] + $Reply[$offset+3]
        $length = 256 * $Reply[$offset+8] + $Reply[$offset+9]
        $offset += 10
        if ($offset + $length -gt $Reply.Length) { throw 'Incomplete DNS answer data.' }
        if ($answerType -eq $type -and $class -eq 1 -and $length -eq $size) {
            $address = [ipaddress]::new([byte[]]$Reply[$offset..($offset+$size-1)])
            [pscustomobject]@{ IPAddress = $address.ToString() }
        }
        $offset += $length
    }
}
