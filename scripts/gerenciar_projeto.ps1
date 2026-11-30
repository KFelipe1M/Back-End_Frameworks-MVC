param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("Start", "Status", "Stop", "Setup")]
    [string]$Action
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$VenvDir = Join-Path $ProjectRoot "venv"
$VenvPython = Join-Path $VenvDir "Scripts\python.exe"
$VenvPip = Join-Path $VenvDir "Scripts\pip.exe"
$RequirementsFile = Join-Path $ProjectRoot "requirements.txt"
$EnvFile = Join-Path $ProjectRoot ".env"
$EnvExampleFile = Join-Path $ProjectRoot ".env.example"
$RunFile = Join-Path $ProjectRoot "run.py"
$PidFile = Join-Path $ProjectRoot ".flask_server.pid"
$DbFile = Join-Path $ProjectRoot "instance\meu_banco_flask.db"
$ServerUrl = "http://127.0.0.1:5000/"
$Port = 5000

function Get-SystemPython {
    $pythonCmd = Get-Command python -ErrorAction SilentlyContinue
    if ($pythonCmd) {
        return @{ Exe = "python"; PrefixArgs = @() }
    }
    $pyCmd = Get-Command py -ErrorAction SilentlyContinue
    if ($pyCmd) {
        return @{ Exe = "py"; PrefixArgs = @("-3") }
    }
    return $null
}

function Test-ServerListening {
    try {
        $conn = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($conn) { return $conn }
    } catch { }
    return $null
}

function Test-DependenciesInstalled {
    if (-not (Test-Path $VenvPython)) { return $false }
    & $VenvPython -c "import flask, flask_sqlalchemy, dotenv, pymysql" 2>$null
    return ($LASTEXITCODE -eq 0)
}

function Ensure-Environment {
    param([switch]$ForceReinstall)

    Write-Host "[1/4] Verificando Python instalado..." -ForegroundColor Cyan
    $sysPython = Get-SystemPython
    if (-not $sysPython) {
        Write-Host "[ERRO] Python 3 nao encontrado no PATH deste computador." -ForegroundColor Red
        Write-Host "       Instale em: https://www.python.org/downloads/ (marque 'Add Python to PATH')." -ForegroundColor Yellow
        exit 1
    }
    $ver = & $sysPython.Exe @($sysPython.PrefixArgs + @("--version")) 2>&1
    Write-Host "      OK: $ver" -ForegroundColor Green

    Write-Host "[2/4] Verificando arquivo .env..." -ForegroundColor Cyan
    if (-not (Test-Path $EnvFile)) {
        if (Test-Path $EnvExampleFile) {
            Copy-Item $EnvExampleFile $EnvFile
            Write-Host "      Criado .env a partir de .env.example (SQLite padrao pronto para uso)." -ForegroundColor Green
        } else {
            Write-Host "      Aviso: .env.example nao encontrado. Sera usado o fallback SQLite automatico." -ForegroundColor Yellow
        }
    } else {
        Write-Host "      OK: .env ja existe." -ForegroundColor Green
    }

    Write-Host "[3/4] Verificando ambiente virtual (venv)..." -ForegroundColor Cyan
    if (-not (Test-Path $VenvPython)) {
        Write-Host "      Criando ambiente virtual em $VenvDir..." -ForegroundColor Yellow
        & $sysPython.Exe @($sysPython.PrefixArgs + @("-m", "venv", $VenvDir))
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[ERRO] Falha ao criar o ambiente virtual (venv)." -ForegroundColor Red
            exit 1
        }
        Write-Host "      OK: venv criado." -ForegroundColor Green
    } else {
        Write-Host "      OK: venv ja existe." -ForegroundColor Green
    }

    Write-Host "[4/4] Verificando dependencias Python..." -ForegroundColor Cyan
    if ($ForceReinstall -or -not (Test-DependenciesInstalled)) {
        Write-Host "      Instalando dependencias de requirements.txt..." -ForegroundColor Yellow
        & $VenvPip install -r $RequirementsFile
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[ERRO] Falha ao instalar dependencias. Verifique sua conexao com a internet." -ForegroundColor Red
            exit 1
        }
        Write-Host "      OK: Dependencias instaladas com sucesso." -ForegroundColor Green
    } else {
        Write-Host "      OK: Dependencias ja instaladas (pulando pip install)." -ForegroundColor Green
    }
}

function Start-FlaskServer {
    Ensure-Environment

    $existing = Test-ServerListening
    if ($existing) {
        Write-Host ""
        Write-Host "[INFO] O servidor Flask ja esta rodando na porta $Port (PID $($existing.OwningProcess))." -ForegroundColor Green
        return
    }

    Write-Host ""
    Write-Host "Iniciando servidor Flask em $ServerUrl..." -ForegroundColor Cyan

    # Inicia em uma janela minimizada para nao travar o menu e permitir acompanhar logs se necessario
    $proc = Start-Process -FilePath $VenvPython `
        -ArgumentList "`"$RunFile`"" `
        -WorkingDirectory $ProjectRoot `
        -WindowStyle Minimized `
        -PassThru

    Set-Content -Path $PidFile -Value $proc.Id -Encoding ASCII

    # Aguarda o servidor responder HTTP 200 (ate 15 segundos)
    $ready = $false
    for ($i = 0; $i -lt 30; $i++) {
        Start-Sleep -Milliseconds 500
        try {
            $resp = Invoke-WebRequest -Uri $ServerUrl -UseBasicParsing -TimeoutSec 2
            if ($resp.StatusCode -eq 200) {
                $ready = $true
                break
            }
        } catch {
            # Ainda inicializando
        }
    }

    if ($ready) {
        Write-Host "[OK] Servidor Flask online em $ServerUrl (PID $($proc.Id))." -ForegroundColor Green
        Write-Host "     Credenciais admin: admin@email.com / admin123" -ForegroundColor Gray
    } else {
        Write-Host "[ERRO] O servidor nao respondeu em $ServerUrl dentro do tempo limite." -ForegroundColor Red
        exit 1
    }
}

function Stop-FlaskServer {
    $stopped = $false

    if (Test-Path $PidFile) {
        $savedPid = (Get-Content $PidFile -ErrorAction SilentlyContinue | Select-Object -First 1).Trim()
        if ($savedPid -match '^\d+$') {
            $proc = Get-Process -Id ([int]$savedPid) -ErrorAction SilentlyContinue
            if ($proc) {
                Stop-Process -Id ([int]$savedPid) -Force -ErrorAction SilentlyContinue
                $stopped = $true
                Write-Host "[OK] Processo Flask (PID $savedPid) encerrado." -ForegroundColor Green
            }
        }
        Remove-Item $PidFile -Force -ErrorAction SilentlyContinue
    }

    # Garante encerramento de processos filhos do reloader do Flask na porta 5000
    $listening = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    foreach ($conn in $listening) {
        $ownerPid = $conn.OwningProcess
        if ($ownerPid -and $ownerPid -gt 0) {
            Stop-Process -Id $ownerPid -Force -ErrorAction SilentlyContinue
            $stopped = $true
            Write-Host "[OK] Servidor na porta $Port (PID $ownerPid) encerrado." -ForegroundColor Green
        }
    }

    if (-not $stopped) {
        Write-Host "[INFO] Nenhum servidor Flask estava rodando na porta $Port." -ForegroundColor Yellow
    } else {
        Write-Host "[INFO] Dados do banco preservados." -ForegroundColor Cyan
    }
}

function Show-Status {
    Write-Host "==== STATUS DO PROJETO FLASK MVC ====" -ForegroundColor Cyan
    Write-Host "Pasta do projeto : $ProjectRoot"

    $conn = Test-ServerListening
    if ($conn) {
        Write-Host "Servidor Flask   : RODANDO em $ServerUrl (PID $($conn.OwningProcess))" -ForegroundColor Green
    } else {
        Write-Host "Servidor Flask   : PARADO" -ForegroundColor Yellow
    }

    if (Test-Path $VenvPython) {
        Write-Host "Ambiente venv    : OK" -ForegroundColor Green
    } else {
        Write-Host "Ambiente venv    : NAO CRIADO (use opcao [1] ou [4])" -ForegroundColor Yellow
    }

    if (Test-DependenciesInstalled) {
        Write-Host "Dependencias     : OK (Flask, SQLAlchemy, dotenv, PyMySQL)" -ForegroundColor Green
    } else {
        Write-Host "Dependencias     : PENDENTES (use opcao [1] ou [4])" -ForegroundColor Yellow
    }

    if (Test-Path $EnvFile) {
        $dbLine = Get-Content $EnvFile | Where-Object { $_ -match '^\s*DATABASE_URL=' } | Select-Object -First 1
        Write-Host "Arquivo .env     : OK ($dbLine)" -ForegroundColor Green
    } else {
        Write-Host "Arquivo .env     : AUSENTE (usara fallback SQLite automatico)" -ForegroundColor Yellow
    }

    if (Test-Path $DbFile) {
        $sizeKb = [math]::Round((Get-Item $DbFile).Length / 1KB, 1)
        Write-Host "Banco SQLite     : OK ($DbFile - ${sizeKb} KB)" -ForegroundColor Green
    } else {
        Write-Host "Banco SQLite     : Sera criado automaticamente ao iniciar o servidor" -ForegroundColor Yellow
    }
}

switch ($Action) {
    "Start"  { Start-FlaskServer }
    "Status" { Show-Status }
    "Stop"   { Stop-FlaskServer }
    "Setup"  { Ensure-Environment -ForceReinstall }
}
