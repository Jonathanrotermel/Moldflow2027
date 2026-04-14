[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:8080/")
$listener.Start()
Write-Host "Server started on http://localhost:8080/"

$root = (Get-Location).Path

while ($listener.IsListening) {
    $context = $listener.GetContext()
    $request = $context.Request
    $response = $context.Response
    $path = [System.Uri]::UnescapeDataString($request.Url.LocalPath)

    if ($path -eq "/") { $path = "/index.html" }

    $relativePath = $path.TrimStart("/").Replace("/", "\")
    $filePath = [System.IO.Path]::Combine($root, $relativePath)

    Write-Host "Requested: $path -> $filePath"

    if ([System.IO.File]::Exists($filePath)) {
        $bytes = [System.IO.File]::ReadAllBytes($filePath)
        $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
        
        $ct = "application/octet-stream"
        if ($ext -eq ".html") { $ct = "text/html; charset=utf-8" }
        if ($ext -eq ".css") { $ct = "text/css; charset=utf-8" }
        if ($ext -eq ".js") { $ct = "application/javascript; charset=utf-8" }
        if ($ext -eq ".png") { $ct = "image/png" }
        if ($ext -eq ".jpg") { $ct = "image/jpeg" }
        if ($ext -eq ".svg") { $ct = "image/svg+xml" }
        if ($ext -eq ".woff2") { $ct = "font/woff2" }

        $response.ContentType = $ct
        $response.ContentLength64 = $bytes.Length
        $response.OutputStream.Write($bytes, 0, $bytes.Length)
        Write-Host "  200 OK ($ct, $($bytes.Length) bytes)"
    } else {
        $response.StatusCode = 404
        $msg = [System.Text.Encoding]::UTF8.GetBytes("Not Found: $path")
        $response.OutputStream.Write($msg, 0, $msg.Length)
        Write-Host "  404 Not Found"
    }

    $response.OutputStream.Close()
}
