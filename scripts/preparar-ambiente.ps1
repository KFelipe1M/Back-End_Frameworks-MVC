param(
    [switch]$ForceInstall
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$VenvDir = Join-Path $ProjectRoot "venv"
$VenvPython = Join-Path $VenvDir "Scripts\python.exe"
$RequirementsFile = Join-Path $ProjectRoot "requirements.txt"
$EnvFile = Join-Path $ProjectRoot ".env"
$EnvExampleFile = Join-Path $ProjectRoot ".env.example"

Write-Host "=== Verificando ambiente do projeto Flask MVC ===" -ForegroundColor Cyan
Write-Host "Pasta do projeto: $ProjectRoot"

# 1. Localizar Python no sistema (caso ainda nao exista venv)
function Resolve-SystemPython {
    $cmd = Get-Command python -ErrorAction SilentlyContinue
    if ($cmd) {
        try {
            $ver = & $cmd.Source --version 2>&1
            if ($LASTEXITCODE -eq 0 -and $ver -match "Python 3\.") {
                return @{ Exe = $cmd.Source; Args = @() }
            }
        } catch {}
    }

    $pyCmd = Get-Command py -ErrorAction SilentlyContinue
    if ($pyCmd) {
        try {
            $ver = & $pyCmd.Source -3 --version 2>&1
            if ($LASTEXITCODE -eq 0 -and $ver -match "Python 3\.") {
                return @{ Exe = $pyCmd.Source; Args = @("-3") }
            }
        } catch {}
    }

    return $null
}

# 2. Criar venv se nao existir
if (-not (Test-Path $VenvPython)) {
    Write-Host "[1/3] Ambiente virtual (venv) nao encontrado. Verificando Python 3..." -ForegroundColor Yellow
    $sysPy = Resolve-SystemPython
    if (-not $sysPy) {
        Write-Host ""
        Write-Host "ERRO: Python 3 nao encontrado neste computador." -ForegroundColor Red
        Write-Host "Instale o Python 3 em: https://www.python.org/downloads/" -ForegroundColor Yellow
        Write-Host "IMPORTANTE: Na instalacao, marque a opcao 'Add Python to PATH'." -ForegroundColor Yellow
        exit 1
    }

    Write-Host "Criando ambiente virtual em $VenvDir ..." -ForegroundColor Cyan
    & $sysPy.Exe @($sysPy.Args + @("-m", "venv", $VenvDir))
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $VenvPython)) {
        Write-Host "ERRO: Falha ao criar o ambiente virtual (venv)." -ForegroundColor Red
        exit 1
    }
    Write-Host "Ambiente virtual criado com sucesso." -ForegroundColor Green
} else {
    Write-Host "[1/3] Ambiente virtual (venv) encontrado." -ForegroundColor Green
}

# 3. Verificar / instalar dependencias
$needsInstall = $ForceInstall.IsPresent
if (-not $needsInstall) {
    & $VenvPython -c "import flask, flask_sqlalchemy, dotenv, pymysql" 2>$null
    if ($LASTEXITCODE -ne 0) {
        $needsInstall = $true
    }
}

if ($needsInstall) {
    if (-not (Test-Path $RequirementsFile)) {
        Write-Host "ERRO: Arquivo requirements.txt nao encontrado em $ProjectRoot" -ForegroundColor Red
        exit 1
    }
    Write-Host "[2/3] Instalando dependencias do requirements.txt..." -ForegroundColor Yellow
    & $VenvPython -m pip install -r $RequirementsFile
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERRO: Falha ao instalar dependencias. Verifique sua conexao com a internet." -ForegroundColor Red
        exit 1
    }
    Write-Host "Dependencias instaladas com sucesso." -ForegroundColor Green
} else {
    Write-Host "[2/3] Dependencias Python ja instaladas." -ForegroundColor Green
}

# 4. Criar .env a partir do .env.example se ainda nao existir
if (-not (Test-Path $EnvFile)) {
    if (Test-Path $EnvExampleFile) {
        Copy-Item $EnvExampleFile $EnvFile
        Write-Host "[3/3] Arquivo .env criado automaticamente a partir do .env.example (SQLite padrao)." -ForegroundColor Green
    } else {
        Write-Host "[3/3] Aviso: .env.example nao encontrado; o app usara o fallback SQLite automaticamente." -ForegroundColor Yellow
    }
} else {
    Write-Host "[3/3] Arquivo .env ja configurado." -ForegroundColor Green
}

Write-Host "Ambiente pronto!" -ForegroundColor Green
exit 0
