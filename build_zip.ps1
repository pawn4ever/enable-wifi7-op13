$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$baseDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$srcDir = Join-Path $baseDir 'src'
$zipPath = Join-Path $baseDir 'enable-wifi7-op13-v1.0.zip'

if (Test-Path $zipPath) {
    Remove-Item -Force $zipPath
}

$files = @(
    @{ Rel = 'module.prop'; Mode = 0x81A4 }, # 0100644
    @{ Rel = 'service.sh'; Mode = 0x81ED },  # 0100755
    @{ Rel = 'META-INF/com/google/android/update-binary'; Mode = 0x81ED },
    @{ Rel = 'META-INF/com/google/android/updater-script'; Mode = 0x81A4 }
)

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$fs = [System.IO.File]::Open($zipPath, [System.IO.FileMode]::Create)
try {
    $archive = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create, $false)
    try {
        foreach ($f in $files) {
            $fullPath = Join-Path $srcDir ($f.Rel -replace '/', '\')
            $text = [System.IO.File]::ReadAllText($fullPath)
            # Normalize to LF only
            $text = $text -replace "`r`n", "`n" -replace "`r", "`n"
            $bytes = $utf8NoBom.GetBytes($text)
            # Also save normalized LF bytes back to src file
            [System.IO.File]::WriteAllBytes($fullPath, $bytes)

            $entry = $archive.CreateEntry($f.Rel, [System.IO.Compression.CompressionLevel]::Optimal)
            if ($entry.PSObject.Properties.Match('ExternalAttributes').Count -gt 0) {
                $entry.ExternalAttributes = ($f.Mode -shl 16)
            }
            $es = $entry.Open()
            try {
                $es.Write($bytes, 0, $bytes.Length)
            } finally {
                $es.Dispose()
            }
        }
    } finally {
        $archive.Dispose()
    }
} finally {
    $fs.Dispose()
}

# Verify archive contents
$verifyArchive = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
try {
    Write-Output "Created: $zipPath ($((Get-Item $zipPath).Length) bytes)"
    foreach ($e in $verifyArchive.Entries) {
        $s = $e.Open()
        $ms = New-Object System.IO.MemoryStream
        $s.CopyTo($ms)
        $s.Dispose()
        $arr = $ms.ToArray()
        $hasCR = $arr -contains 13
        $hasBOM = ($arr.Length -ge 3 -and $arr[0] -eq 0xEF -and $arr[1] -eq 0xBB -and $arr[2] -eq 0xBF)
        Write-Output ("  {0} | {1} bytes | CR={2} | BOM={3}" -f $e.FullName, $e.Length, $hasCR, $hasBOM)
    }
} finally {
    $verifyArchive.Dispose()
}
