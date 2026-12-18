$ErrorActionPreference = 'SilentlyContinue'

function Test-Port8081 {
    try {
        $client = New-Object System.Net.Sockets.TcpClient
        $iar = $client.BeginConnect('127.0.0.1', 8081, $null, $null)
        $ok = $iar.AsyncWaitHandle.WaitOne(250, $false)
        if ($ok -and $client.Connected) {
            $client.EndConnect($iar)
            $client.Close()
            return $true
        }
        $client.Close()
    } catch {}
    return $false
}

if (Test-Port8081) {
    Write-Output '[OK] Server API Hanna Kost (port 8081) sudah aktif.'
    exit 0
}

$phpExe = 'C:\laragon\bin\php\php-8.3.36-Win32-vs16-x64\php.exe'
$backendDir = 'D:\laragon\www\Kost'

if (-not (Test-Path $phpExe)) {
    Write-Output "[PERINGATAN] PHP Laragon tidak ditemukan di $phpExe"
    exit 0
}

Write-Output '[INFO] Menyalakan Server API CodeIgniter 4 di port 8081...'
Start-Process -FilePath $phpExe `
    -ArgumentList 'spark', 'serve', '--host', '0.0.0.0', '--port', '8081' `
    -WorkingDirectory $backendDir `
    -WindowStyle Hidden

for ($i = 0; $i -lt 20; $i++) {
    Start-Sleep -Milliseconds 250
    if (Test-Port8081) {
        Write-Output '[OK] Server API Hanna Kost (port 8081) berhasil dinyalakan!'
        exit 0
    }
}

Write-Output '[PERINGATAN] Server API belum merespons dalam 5 detik. Pastikan Laragon aktif.'
exit 0
