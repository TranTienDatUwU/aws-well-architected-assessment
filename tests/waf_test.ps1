param(
    [Parameter(Mandatory = $true)]
    [string]$Dns
)

$base = "http://$Dns"

$tests = @(
    @{ Name = "Normal";        Path = "/" },
    @{ Name = "Health";        Path = "/health" },
    @{ Name = "SQLi";          Path = "/?id=1%27%20OR%20%271%27%3D%271" },
    @{ Name = "XSS";           Path = "/?q=%3Cscript%3Ealert(1)%3C%2Fscript%3E" }
)

Write-Host "Run at: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Write-Host "Target: $base"

$results = foreach ($t in $tests) {
    $code = curl.exe -s -o NUL -w "%{http_code}" "$base$($t.Path)"
    [pscustomobject]@{
        Test   = $t.Name
        Status = $code
        Path   = $t.Path
    }
}

$results | Format-Table -AutoSize
