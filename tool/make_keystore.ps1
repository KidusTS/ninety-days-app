# One-time: creates the release keystore and android/key.properties.
# Both files are gitignored. BACK THE .jks UP outside this repo: if it is
# lost, existing installs can never be updated by a new release.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$jks = Join-Path $root 'android\app\upload-keystore.jks'
if (Test-Path $jks) { throw "$jks already exists; refusing to overwrite." }

$pw = Read-Host 'Choose a keystore password (min 6 chars)' -AsSecureString
$plain = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto(
  [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($pw))

keytool -genkeypair -v -keystore $jks -storetype PKCS12 -alias ninety `
  -keyalg RSA -keysize 2048 -validity 10000 `
  -storepass $plain -keypass $plain -dname 'CN=90 Days'

@"
storeFile=app/upload-keystore.jks
storePassword=$plain
keyAlias=ninety
keyPassword=$plain
"@ | Set-Content -Encoding ascii (Join-Path $root 'android\key.properties')
Write-Host "Done. Now back up $jks and your password somewhere safe."
