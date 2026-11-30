$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$VenvPython = Join-Path $ProjectRoot "venv\Scripts\python.exe"
$InstanceDir = Join-Path $ProjectRoot "instance"
$PidFile = Join-Path $InstanceDir "flask_server.pid"
$LogOut = Join-Path $InstanceDir "flask_server.log"
$LogErr = Join-Path $InstanceDir "flask_server_err.log"
$ServerUrl = "http://127.0.0.1:5000/"

# 1. Garante que venv, dependencias e .env estao prontos
& (Join-Path $PSScriptRoot "preparar-ambiente.ps1")
if ($LASTEXITCODE -ne 0) {
    exit 1
}

# 2. Verifica se ja existe um servidor respondendo na porta 5000
function Test-ServerUp {
    try {
        $resp = Invoke-WebRequest -Uri $ServerUrl -UseBasicParsing -TimeoutSec 2
        return ($resp.StatusCode -eq 200)
    } catch {
        return $false
    }
}

if (Test-ServerUp) {
    Write-Host ""
    Write-Host "O servidor Flask ja esta rodando em $ServerUrl" -ForegroundColor Green
    Write-Host "Credenciais de teste: admin@email.com / admin123 | marlon@email.com / senha123" -ForegroundColor Cyan
    exit 0
}

# 3. Garante a pasta instance/ para armazenar PID e logs (ignorada pelo .gitignore)
if (-not (Test-Path $InstanceDir)) {
    New-Item -ItemType Directory -Path $InstanceDir | Out-Null
}

# 4. Inicia o servidor Flask em segundo plano
Write-Host ""
Write-Host "Iniciando servidor Flask em $ServerUrl ..." -ForegroundColor Cyan

$proc = Start-Process -FilePath $VenvPython `
    -ArgumentList "run.py" `
    -WorkingDirectory $ProjectRoot `
    -WindowStyle Hidden `
    -RedirectStandardOutput $LogOut `
    -RedirectStandardError $LogErr `
    -PassThru

$proc.Id | Out-File -FilePath $PidFile -Encoding ascii -Force

# 5. Aguarda o servidor subir (ate 15 segundos)
$ready = $false
for ($i = 0; $i -lt 30; $i++) {
    Start-Sleep -Milliseconds 500
    if ($proc.HasExited) {
        break
    }
    if (Test-ServerUp) {
        $ready = $true
        break
    }
}

if ($ready) {
    Write-Host "Servidor Flask iniciado com sucesso! (PID: $($proc.Id))" -ForegroundColor Green
    Write-Host "URL: $ServerUrl" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Credenciais iniciais (seed automatico):" -ForegroundColor White
    Write-Host "  Admin : admin@email.com / admin123" -ForegroundColor Gray
    Write-Host "  Comum : marlon@email.com / senha123" -ForegroundColor Gray
    exit 0
} else {
    Write-Host "ERRO: O servidor Flask nao respondeu em $ServerUrl." -ForegroundColor Red
    if (Test-Path $LogErr) {
        Write-Host "--- Ultimas linhas de erro ---" -ForegroundColor Yellow
        Get-Content $LogErr -Tail 20
    }
    exit 1
}
