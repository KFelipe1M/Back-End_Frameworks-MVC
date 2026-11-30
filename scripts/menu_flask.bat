@echo off
setlocal EnableExtensions

:menu
cls
echo ========================================================
echo      FLASK MVC - MENU DE EXECUCAO LOCAL (EQUIPE)
echo ========================================================
echo  [1] Iniciar servidor Flask (setup automatico + navegador)
echo  [2] Abrir aplicacao no navegador (http://127.0.0.1:5000)
echo  [3] Status do servidor, ambiente e banco de dados
echo  [4] Reinstalar / atualizar dependencias (venv + pip)
echo  [5] Parar servidor Flask (mantem os dados do banco)
echo  [6] Sair
echo ========================================================
echo  Credenciais padrao: admin@email.com / admin123
echo ========================================================
echo.
choice /c 123456 /n /m "Escolha uma opcao [1-6]: "

if errorlevel 6 exit /b 0
if errorlevel 5 goto parar
if errorlevel 4 goto setup
if errorlevel 3 goto status
if errorlevel 2 goto abrir
goto iniciar

:iniciar
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0gerenciar_projeto.ps1" -Action Start
if errorlevel 1 (
    echo.
    echo [ERRO] Nao foi possivel iniciar o servidor. Confira as mensagens acima.
    pause
    goto menu
)
start "" "http://127.0.0.1:5000/"
echo.
echo Aplicacao aberta no navegador padrao: http://127.0.0.1:5000/
pause
goto menu

:abrir
start "" "http://127.0.0.1:5000/"
echo.
echo Navegador aberto em http://127.0.0.1:5000/
pause
goto menu

:status
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0gerenciar_projeto.ps1" -Action Status
echo.
pause
goto menu

:setup
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0gerenciar_projeto.ps1" -Action Setup
echo.
pause
goto menu

:parar
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0gerenciar_projeto.ps1" -Action Stop
echo.
pause
goto menu
