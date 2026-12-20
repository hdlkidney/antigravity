param(
    [int]$Port = 8080
)

$rootFull = [System.IO.Path]::GetFullPath($PSScriptRoot)
$prefix = "http://localhost:$Port/"

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)
$listener.Start()

Write-Output "Serving $rootFull at $prefix"

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        $rawPath = [System.Uri]::UnescapeDataString($request.Url.AbsolutePath)
        $relative = $rawPath.TrimStart('/')

        if ([string]::IsNullOrEmpty($relative)) {
            $candidate = Join-Path $rootFull "index.html"
        }
        else {
            $candidate = [System.IO.Path]::GetFullPath((Join-Path $rootFull $relative))
        }

        if (-not $candidate.StartsWith($rootFull, [System.StringComparison]::OrdinalIgnoreCase)) {
            $response.StatusCode = 403
            $bytes = [System.Text.Encoding]::UTF8.GetBytes("Forbidden")
            $response.ContentType = "text/plain; charset=utf-8"
        }
        else {
            if (Test-Path -Path $candidate -PathType Container) {
                $candidate = Join-Path $candidate "index.html"
            }

            if (Test-Path -Path $candidate -PathType Leaf) {
                $bytes = [System.IO.File]::ReadAllBytes($candidate)
                $ext = [System.IO.Path]::GetExtension($candidate).ToLowerInvariant()
                switch ($ext) {
                    ".html" { $response.ContentType = "text/html; charset=utf-8" }
                    ".htm"  { $response.ContentType = "text/html; charset=utf-8" }
                    ".css"  { $response.ContentType = "text/css; charset=utf-8" }
                    ".js"   { $response.ContentType = "application/javascript; charset=utf-8" }
                    ".json" { $response.ContentType = "application/json; charset=utf-8" }
                    default { $response.ContentType = "application/octet-stream" }
                }
                $response.StatusCode = 200
            }
            else {
                $response.StatusCode = 404
                $bytes = [System.Text.Encoding]::UTF8.GetBytes("Not Found: $rawPath")
                $response.ContentType = "text/plain; charset=utf-8"
            }
        }

        $response.ContentLength64 = $bytes.Length
        $response.OutputStream.Write($bytes, 0, $bytes.Length)
        $response.OutputStream.Close()
    }
}
finally {
    $listener.Stop()
    $listener.Close()
}
