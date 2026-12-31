$ErrorActionPreference = 'Stop'
$props = Join-Path $PSScriptRoot '..\android\key.properties'
$dir = Join-Path $HOME '.saasflow'
$store = Join-Path $dir 'release.p12'
if (Test-Path -LiteralPath $props) { throw 'key.properties already exists. No changes made.' }
function Protect-LocalFile($path) {
    $acl = Get-Acl -LiteralPath $path
    $acl.SetAccessRuleProtection($true,$false)
    $user = [Security.Principal.WindowsIdentity]::GetCurrent().User
    $acl.SetAccessRule([Security.AccessControl.FileSystemAccessRule]::new($user,'FullControl','Allow'))
    Set-Acl -LiteralPath $path -AclObject $acl
}
function Read-PrivateValue($prompt) {
    $value = Read-Host -AsSecureString $prompt
    return [Net.NetworkCredential]::new('', $value).Password
}
function Escape-Property([string]$value) {
    return $value.Replace('\','\\').Replace(' ','\ ')
}
try {
    $existing = Read-Host 'Existing keystore path (Enter for local release.p12)'
    if ($existing) { $store = (Resolve-Path -LiteralPath $existing).Path }
    $name = Read-PrivateValue 'Key alias (hidden)'
    if ($name -notmatch '^[a-zA-Z0-9_.-]+$') { throw 'Use a nonempty alias with letters, digits, dash, underscore or dot.' }
    if (-not (Test-Path -LiteralPath $store)) {
        [IO.Directory]::CreateDirectory($dir) | Out-Null
        Write-Host 'Create a unique password. Enter certificate details in keytool. Do not use production credentials.'
        & keytool -genkeypair -storetype PKCS12 -keystore $store -alias $name -keyalg RSA -keysize 3072 -validity 10000
        if ($LASTEXITCODE -ne 0) { throw 'Key creation failed.' }
        Protect-LocalFile $store
    }
    $pass = Read-PrivateValue 'Re-enter store password for local Gradle configuration'
    if (!$pass) { throw 'Empty password.' }
    $keyPass = Read-PrivateValue 'Key password (Enter if same as store password)'
    if (!$keyPass) { $keyPass = $pass }
    $file = [IO.File]::Open($props,'CreateNew','Write','None')
    $file.Dispose()
    Protect-LocalFile $props
    $lines = @("storeFile=$(Escape-Property $store)", "keyAlias=$name", "storePassword=$(Escape-Property $pass)", "keyPassword=$(Escape-Property $keyPass)")
    [IO.File]::WriteAllLines($props,$lines,[Text.UTF8Encoding]::new($false))
    Write-Host 'Local signing configuration created. Keep an encrypted offline backup.'
} finally {
    Remove-Variable pass,keyPass,lines,name -ErrorAction SilentlyContinue
}
