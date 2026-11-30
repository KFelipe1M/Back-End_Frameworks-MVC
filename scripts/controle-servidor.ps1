param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("Status", "Stop", "ResetDb")]
    [string]$Action
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$VenvPython = Join-Path $ProjectRoot "venv\Scripts\python.exe"
$InstanceDir = Join-Path $ProjectRoot "instance"
$PidFile = Join-Path $InstanceDir "flask_server.pid"
$DbFile = Join-Path $InstanceDir "meu_banco_flask.db"
$EnvFile = Join-Path $ProjectRoot ".env"
$ServerUrl = "http://127.0.0.1:5000/"

function Test-ServerUp {
    try {
        $resp = Invoke-WebRequest -Uri $ServerUrl -UseBasicParsing -TimeoutSec 2
        return ($resp.StatusCode -eq 200)
    } catch {
        return $false
    }
}

function Get-ListeningPidsOnPort5000 {
    try {
        $conns = Get-NetTCPConnection -LocalPort 5000 -State Listen -ErrorAction SilentlyContinue
        if ($conns) {
            return ($conns | Select-Object -ExpandProperty OwningProcess -Unique)
        }
    } catch {}
    return @()
}

function Stop-FlaskServer {
    $stoppedAny = $false
    $pidsToStop = New-Object System.Collections.Generic.HashSet[int]

    if (Test-Path $PidFile) {
        $rawPid = (Get-Content $PidFile -ErrorAction SilentlyContinue | Select-Object -First 1)
        if ($rawPid -match '^\d+$') {
            [void]$pidsToStop.Add([int]$rawPid)
        }
    }

    foreach ($p in (Get-ListeningPidsOnPort5000)) {
        [void]$pidsToStop.Add([int]$p)
    }

    # Inclui eventuais processos filhos (ex: Werkzeug reloader)
    foreach ($parentPid in @($pidsToStop)) {
        try {
            $children = Get-CimInstance Win32_Process -Filter "ParentProcessId = $parentPid" -ErrorAction SilentlyContinue
            foreach ($child in $children) {
                [void]$pidsToStop.Add([int]$child.ProcessId)
            }
        } catch {}
    }

    foreach ($targetPid in $pidsToStop) {
        try {
            $proc = Get-Process -Id $targetPid -ErrorAction SilentlyContinue
            if ($proc) {
                Stop-Process -Id $targetPid -Force -ErrorAction SilentlyContinue
                Write-Host "Processo Flask encerrado (PID: $targetPid)." -ForegroundColor Yellow
                $stoppedAny = $true
            }
        } catch {}
    }

    if (Test-Path $PidFile) {
        Remove-Item $PidFile -Force -ErrorAction SilentlyContinue
    }

    if (-not $stoppedAny) {
        Write-Host "Nenhum servidor Flask estava rodando na porta 5000." -ForegroundColor Gray
    } else {
        Write-Host "Servidor parado. Os dados do banco foram mantidos." -ForegroundColor Green
    }
}

switch ($Action) {
    "Status" {
        Write-Host "=== STATUS DO PROJETO FLASK MVC ===" -ForegroundColor Cyan

        # Status venv
        if (Test-Path $VenvPython) {
            Write-Host "Ambiente virtual (venv): OK" -ForegroundColor Green
        } else {
            Write-Host "Ambiente virtual (venv): NAO CRIADO (use a opcao [1] ou [2])" -ForegroundColor Yellow
        }

        # Status .env
        if (Test-Path $EnvFile) {
            $dbLine = (Get-Content $EnvFile | Where-Object { $_ -match '^\s*DATABASE_URL=' } | Select-Object -First 1)
            Write-Host "Arquivo .env           : OK ($dbLine)" -ForegroundColor Green
        } else {
            Write-Host "Arquivo .env           : AUSENTE (fallback SQLite ativo)" -ForegroundColor Yellow
        }

        # Status servidor
        $pids = @(Get-ListeningPidsOnPort5000)
        $serverUp = Test-ServerUp
        if (-not $pids.Count -and (Test-Path $PidFile)) {
            $rawPid = (Get-Content $PidFile -ErrorAction SilentlyContinue | Select-Object -First 1)
            if ($rawPid -match '^\d+$' -and (Get-Process -Id ([int]$rawPid) -ErrorAction SilentlyContinue)) {
                $pids = @([int]$rawPid)
            }
        }

        if ($serverUp -or $pids.Count -gt 0) {
            $pidText = if ($pids.Count -gt 0) { " (PID: $($pids -join ', '))" } else { "" }
            Write-Host "Servidor Flask (5000)  : RODANDO$pidText - $ServerUrl" -ForegroundColor Green
        } else {
            Write-Host "Servidor Flask (5000)  : PARADO" -ForegroundColor Yellow
        }

        # Status banco
        if (Test-Path $DbFile) {
            $sizeKb = [math]::Round((Get-Item $DbFile).Length / 1KB, 2)
            Write-Host "Banco SQLite local     : OK ($DbFile - $sizeKb KB)" -ForegroundColor Green
        } else {
            Write-Host "Banco SQLite local     : Ainda nao criado (sera gerado ao iniciar)" -ForegroundColor Yellow
        }

        # Contagem de usuarios se venv existir
        if (Test-Path $VenvPython) {
            Push-Location $ProjectRoot
            try {
                $countOut = & $VenvPython -c "import run; from app.models.user import User; ctx = run.app.app_context(); ctx.push(); print(User.query.count()); ctx.pop()" 2>$null
                if ($LASTEXITCODE -eq 0 -and $countOut -match '^\d+$') {
                    Write-Host "Usuarios cadastrados   : $countOut" -ForegroundColor Cyan
                }
            } finally {
                Pop-Location
            }
        }
    }

    "Stop" {
        Stop-FlaskServer
    }

    "ResetDb" {
        Write-Host "=== Resetando banco SQLite local ===" -ForegroundColor Cyan
        Stop-FlaskServer
        Start-Sleep -Milliseconds 500

        if (Test-Path $DbFile) {
            Remove-Item $DbFile -Force
            Write-Host "Banco antigo removido: $DbFile" -ForegroundColor Yellow
        }

        if (-not (Test-Path $VenvPython)) {
            & (Join-Path $PSScriptRoot "preparar-ambiente.ps1")
            if ($LASTEXITCODE -ne 0) { exit 1 }
        }

        Push-Location $ProjectRoot
        try {
            & $VenvPython -c "import run; run.init_db(); print('Banco recriado com seeds iniciais (admin@email.com e marlon@email.com).')"
            if ($LASTEXITCODE -ne 0) {
                Write-Host "ERRO: Falha ao recriar o banco de dados." -ForegroundColor Red
                exit 1
            }
        } finally {
            Pop-Location
        }
        Write-Host "Reset concluido com sucesso!" -ForegroundColor Green
    }
}
