$ErrorActionPreference = "Stop"
$Utf8 = [System.Text.UTF8Encoding]::new($false)
Add-Type -AssemblyName System.IO.Compression

$Proj = "C:\src\gorp_games\gorp_kafe"
$TplPath = "C:\src\gorp_games\gorp_kafe\web\kafe_template.html"
$GameCode = "GORP-KAFE-01"
$ApiKey = "gorp_live_GKF7mP4vR9wQ2xL8tY5nC3jF6bD1sA0e"
$SignKey = "gkf9N4pR7tV1xZ5cB9fH2jL6mQ0sW3yA7eG1iK5oP9rT2vY6zC0dF4hJ8lN3qM5w"
$Stamp = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds().ToString()

Set-Location $Proj
Write-Host "=== [1/3] GORP KAFE DART ANALIZI ===" -ForegroundColor Cyan
$ErrorActionPreference = "Continue"
$pOut = flutter analyze lib --no-pub 2>&1
$ErrorActionPreference = "Stop"
$pErr = @($pOut | Where-Object { $_ -match "^\s*error\s*-" })
if ($pErr.Count -gt 0) {
  $pErr | ForEach-Object { Write-Host $_ -ForegroundColor Red }
  throw "Dart analiz hatasi tespit edildi."
}

Write-Host "=== [2/3] FLUTTER WEB DERLEMESI ===" -ForegroundColor Cyan
$WebDir = Join-Path $Proj "build\web"
if (Test-Path $WebDir) { Remove-Item $WebDir -Recurse -Force }
$ErrorActionPreference = "Continue"
flutter build web --release --no-web-resources-cdn --base-href ("/builds/" + $GameCode + "/")
$Exit = $LASTEXITCODE
$ErrorActionPreference = "Stop"
if ($Exit -ne 0) { throw "Flutter web derleme hatasi." }

$CkDir = Join-Path $WebDir "canvaskit"
Get-ChildItem -Path $CkDir -Filter "skwasm*" -File -ErrorAction SilentlyContinue | Remove-Item -Force
Get-ChildItem -Path $WebDir -Include "*.symbols","*.map" -Recurse -File -ErrorAction SilentlyContinue | Remove-Item -Force

# Eski Flutter Service Worker onbellegini temizleyen pasif SW yaz
$CleanSw = @"
// GKF-SW-$Stamp
self.addEventListener('install', function() { self.skipWaiting(); });
self.addEventListener('activate', function(event) {
  event.waitUntil(
    caches.keys().then(function(keys) {
      return Promise.all(keys.map(function(k) { return caches.delete(k); }));
    }).then(function() {
      return self.clients.claim();
    })
  );
});
"@
[System.IO.File]::WriteAllText((Join-Path $WebDir "flutter_service_worker.js"), $CleanSw, $Utf8)

$BootFile = Join-Path $WebDir "flutter_bootstrap.js"
$BootJs = [System.IO.File]::ReadAllText($BootFile, $Utf8)
Remove-Item $BootFile -Force

$ChunksDir = Join-Path $WebDir "chunks"
New-Item -ItemType Directory -Force -Path $ChunksDir | Out-Null
$MaxSlice = 92160; $ChunkMap = @{}; $Idx = 0
$KeepIcons = @("og-kibo.jpg", "og-x2.jpg", "og-kafe.jpg", "apple-touch-icon.png", "favicon.png")
$Targets = Get-ChildItem -Path $WebDir -Recurse -File | Where-Object {
  ($_.DirectoryName -ne $ChunksDir) -and ($_.Directory.Name -ne "icons") -and
  ($_.Name -notin $KeepIcons) -and ($_.Extension -notin @(".png", ".jpg", ".jpeg", ".webp")) -and
  (($_.Name -eq "main.dart.js") -or ($_.Extension -in @(".ttf", ".otf")) -or (($_.Length -gt $MaxSlice) -and ($_.Extension -ne ".js")))
}
foreach ($lf in $Targets) {
  $rk = $lf.FullName.Substring($WebDir.Length + 1).Replace("\", "/")
  $rb = [System.IO.File]::ReadAllBytes($lf.FullName)
  $pc = [Math]::Max(1, [int][Math]::Ceiling($rb.Length / $MaxSlice))
  $pl = New-Object System.Collections.Generic.List[string]
  for ($p = 0; $p -lt $pc; $p++) {
    $of = $p * $MaxSlice; $cn = [Math]::Min($MaxSlice, ($rb.Length - $of))
    $pn = "c_" + $Stamp + "_" + $Idx + "_" + $p + ".otf"; $sl = New-Object byte[] $cn
    [Array]::Copy($rb, $of, $sl, 0, $cn)
    [System.IO.File]::WriteAllBytes((Join-Path $ChunksDir $pn), $sl)
    $pl.Add("chunks/" + $pn)
  }
  $ChunkMap[$rk] = $pl.ToArray()
  if ($lf.Name -eq "main.dart.js") { [System.IO.File]::WriteAllText($lf.FullName, "/* chunked $Stamp */", $Utf8) }
  elseif ($lf.Extension -notin @(".ttf", ".otf")) { Remove-Item $lf.FullName -Force }
  $Idx++
}

$MapJson = $ChunkMap | ConvertTo-Json -Depth 5 -Compress
$Html = [System.IO.File]::ReadAllText($TplPath, $Utf8)
$Html = $Html.Replace("__BUILD_STAMP__", $Stamp).Replace("__GAME_CODE__", $GameCode)
$Html = $Html.Replace("__EMBEDDED_MAP_JSON__", $MapJson).Replace("__OFFICIAL_BOOTSTRAP_JS__", $BootJs)
[System.IO.File]::WriteAllText((Join-Path $WebDir "index.html"), $Html, $Utf8)

Write-Host "=== [3/3] SUNUCUYA YUKLENIYOR ===" -ForegroundColor Cyan
$ZipPath = Join-Path $env:TEMP ($GameCode + "_" + $Stamp + ".zip")
if (Test-Path $ZipPath) { Remove-Item $ZipPath -Force }
$fs = [System.IO.File]::Open($ZipPath, [System.IO.FileMode]::Create)
$zip = [System.IO.Compression.ZipArchive]::new($fs, [System.IO.Compression.ZipArchiveMode]::Create)
foreach ($f in (Get-ChildItem -Path $WebDir -Recurse -File)) {
  $rel = $f.FullName.Substring($WebDir.Length + 1).Replace("\", "/")
  $e = $zip.CreateEntry($rel)
  $is = [System.IO.File]::OpenRead($f.FullName); $os = $e.Open()
  $is.CopyTo($os); $os.Close(); $is.Close()
}
$zip.Dispose(); $fs.Close()

$bytes = [System.IO.File]::ReadAllBytes($ZipPath)
$cs = 524288; $tc = [Math]::Ceiling($bytes.Length / $cs)
$uid = [Guid]::NewGuid().ToString("N").Substring(0, 16)
$hm = [System.Security.Cryptography.HMACSHA256]::new([System.Text.Encoding]::UTF8.GetBytes($SignKey))
$hdr = @{ "X-Gorp-Game-Key" = $ApiKey; "Accept" = "application/json" }

for ($i = 0; $i -lt $tc; $i++) {
  $of = $i * $cs; $ln = [Math]::Min($cs, ($bytes.Length - $of))
  $b64 = [Convert]::ToBase64String($bytes, $of, $ln)
  $raw = $GameCode + "|" + $uid + "|" + $i + "|" + $b64.Length
  $sg = ([BitConverter]::ToString($hm.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($raw))) -replace "-", "").ToLowerInvariant()
  $bd = (@{ upload_id = $uid; chunk_index = $i; is_last = ($i -eq ($tc - 1)); chunk_b64 = $b64; signature = $sg } | ConvertTo-Json -Compress)
  Write-Host (" -> Parca " + ($i + 1) + "/" + $tc + " aktariliyor...")
  try {
    Invoke-RestMethod -Method "Post" -Uri "https://games.gorp.com.tr/api/v1/deploy/web-chunk" -Headers $hdr -ContentType "application/json" -Body $bd | Out-Null
  } catch {
    if ($_.Exception.Response) {
      $sr = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
      Write-Host ("SUNUCU YANITI: " + $sr.ReadToEnd()) -ForegroundColor Red
    }
    throw
  }
}

Remove-Item $ZipPath -Force
$LiveUrl = "https://games.gorp.com.tr/builds/" + $GameCode + "/?v=" + $Stamp
$Chk = Invoke-WebRequest -Method "Head" -Uri $LiveUrl -UseBasicParsing
Write-Host (" -> Canli Adres Dogrulamasi: HTTP " + [int]$Chk.StatusCode + " OK") -ForegroundColor Green
Write-Host ("[GORP KAFE YAYINDA] " + $LiveUrl) -ForegroundColor Yellow
Start-Process $LiveUrl