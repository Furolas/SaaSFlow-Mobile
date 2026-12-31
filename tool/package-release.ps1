$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '..')
try {
    $sdk = $env:ANDROID_HOME
    if (!$sdk) { $sdk = $env:ANDROID_SDK_ROOT }
    if (!$sdk) { $sdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
    $tools = Get-ChildItem (Join-Path $sdk 'build-tools') -Directory |
        Where-Object { $_.Name -match '^\d+\.\d+\.\d+$' } |
        Sort-Object { [version]$_.Name } -Descending | Select-Object -First 1
    if (!$tools) { throw 'Android build-tools missing.' }
    $apk = 'build\app\outputs\flutter-apk\app-release.apk'
    if (!(Test-Path android/key.properties)) { throw 'Complete tool/setup-release.ps1 first.' }
    # Do not echo Gradle diagnostics containing local paths or signing settings.
    $ErrorActionPreference = 'Continue'
    $null = & flutter build apk --release --dart-define=API_BASE_URL=https://saasflow-api-jiz4.onrender.com/api/v1 2>&1
    $ErrorActionPreference = 'Stop'
    if ($LASTEXITCODE -ne 0) { throw 'Release build failed. Check local signing and Android SDK.' }
    $signer = Join-Path $tools.FullName 'apksigner.bat'
    $cert = & $signer verify --verbose --print-certs $apk
    if ($LASTEXITCODE -ne 0 -or ($cert -match 'CN=Android Debug') -or
        !($cert -match 'Verified using v[23].*: true')) { throw 'Release signature rejected.' }
    $info = & (Join-Path $tools.FullName 'aapt.exe') dump badging $apk
    if ($LASTEXITCODE -ne 0 -or ($info -match '^application-debuggable') -or
        !($info -match "^package: name='com\.saasflow\.saasflow_mobile' versionCode='1' versionName='1\.0\.0'") -or
        !($info -match "^application-label:'SaaSFlow'") -or
        !($info -match "uses-permission: name='android.permission.INTERNET'")) { throw 'Manifest mismatch.' }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [IO.Compression.ZipFile]::OpenRead((Resolve-Path $apk).Path)
    try {
        foreach ($abi in 'arm64-v8a','armeabi-v7a','x86_64') {
            foreach ($lib in 'libapp.so','libflutter.so') {
                if (!$zip.GetEntry("lib/$abi/$lib")) { throw "Missing $abi/$lib" }
            }
        }
    } finally { $zip.Dispose() }
    $dir = New-Item -ItemType Directory -Force -Path 'build\distribution\v1.0.0'
    $name = 'SaaSFlow-1.0.0.apk'
    $out = Join-Path $dir.FullName $name
    Copy-Item -LiteralPath $apk -Destination $out
    $hash = (Get-FileHash $out -Algorithm SHA256).Hash.ToLowerInvariant()
    [IO.File]::WriteAllText("$out.sha256","$hash  $name" + [char]10,[Text.Encoding]::ASCII)
    Write-Host "Verified signature, manifest and three ABIs. $out"
    Write-Host "Bytes: $((Get-Item $out).Length) SHA-256: $hash"
} finally {
    Pop-Location
}
