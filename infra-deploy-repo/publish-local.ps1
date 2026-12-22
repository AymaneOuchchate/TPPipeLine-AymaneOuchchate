param(
    [ValidatePattern('^[a-zA-Z0-9_][a-zA-Z0-9_.-]{0,127}$')]
    [string]$Tag = ('rel-local-' + (Get-Date -Format 'yyyyMMdd-HHmmss')),
    [string]$Frontend = 'tp-deploiement-frontend:local',
    [string]$Backend = 'tp-deploiement-backend:local'
)

$ErrorActionPreference = 'Stop'

function Invoke-Docker {
    & docker @args
    if ($LASTEXITCODE -ne 0) { throw "Échec Docker ($LASTEXITCODE) : $($args[0])" }
}

$registry = '127.0.0.1:5000'
$name = 'tp-deploiement-registre'
$running = Invoke-Docker ps -a --filter "name=^/$name$" --format '{{.Names}}'
if ($running -eq $name) {
    Invoke-Docker start $name | Out-Null
} else {
    Invoke-Docker run -d --name $name -p "${registry}:5000" -v 'tp-deploiement-registry-data:/var/lib/registry' registry:2 | Out-Null
}

$ready = $false
for ($attempt = 0; $attempt -lt 15; $attempt++) {
    try {
        Invoke-RestMethod "http://$registry/v2/" | Out-Null
        $ready = $true
        break
    } catch {
        Start-Sleep -Seconds 1
    }
}
if (-not $ready) { throw 'Le registre local ne répond pas.' }

$env:FRONTEND_IMAGE = "$registry/tp-deploiement-frontend"
$env:BACKEND_IMAGE = "$registry/tp-deploiement-backend"
$env:FRONTEND_TAG = $Tag
$env:BACKEND_TAG = $Tag

Invoke-Docker tag $Frontend "${env:FRONTEND_IMAGE}:$Tag"
Invoke-Docker tag $Backend "${env:BACKEND_IMAGE}:$Tag"
Invoke-Docker push "${env:FRONTEND_IMAGE}:$Tag"
Invoke-Docker push "${env:BACKEND_IMAGE}:$Tag"

$config = Join-Path $PSScriptRoot '.env.local'
if (-not (Test-Path -LiteralPath $config)) {
    $bytes = New-Object byte[] 24
    $random = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $random.GetBytes($bytes) } finally { $random.Dispose() }
    $password = [BitConverter]::ToString($bytes).Replace('-', '')
    @('POSTGRES_IMAGE=postgres:16-alpine', 'HTTP_PORT=8088', "DB_PASSWORD=$password") |
        Set-Content -LiteralPath $config -Encoding ascii
}

$compose = @('compose', '--project-name', 'tp-deploiement-local', '--env-file', $config,
    '-f', (Join-Path $PSScriptRoot 'compose.yaml'))
Invoke-Docker @compose pull frontend backend
Invoke-Docker @compose up -d --wait --wait-timeout 90
Invoke-Docker @compose ps
$port = if ($env:HTTP_PORT) { $env:HTTP_PORT } else { '8088' }
$page = Invoke-WebRequest "http://127.0.0.1:$port/"
$status = Invoke-RestMethod "http://127.0.0.1:$port/api/status"
if ($page.StatusCode -ne 200 -or $status.backend -ne 'running' -or
    $status.database -ne 'connected' -or $status.version -ne $Tag) {
    throw 'La vérification du déploiement a échoué.'
}
$status | ConvertTo-Json -Compress
