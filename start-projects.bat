@echo off
setlocal

echo --------------------------------------------------------
echo 🚗 Iniciando Ford Service Flow (SOA Architecture) 🚗
echo --------------------------------------------------------

:: Verifica se o Maven está no PATH
where mvn >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ Erro: Maven nao encontrado. Por favor, instale o Maven para continuar.
    pause
    exit /b
)

:: Verifica se o npm está no PATH
where npm >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ Erro: npm nao encontrado. Por favor, instale o Node.js para continuar.
    pause
    exit /b
)

echo 📦 1/3 Iniciando Vehicle-Service (Porta 8081)...
:: Abre em uma nova janela para que o professor veja os logs se quiser
start "Ford: Vehicle-Service (8081)" cmd /c "cd vehicle-service && mvn spring-boot:run"

echo 📦 2/3 Iniciando Quotation-Service (Porta 8082)...
start "Ford: Quotation-Service (8082)" cmd /c "cd quotation-service && mvn spring-boot:run"

echo.
echo ⏳ Aguardando os servicos subirem (aprox. 15 segundos)...
timeout /t 15 /nobreak >nul

echo 🌐 3/3 Iniciando Interface Angular (Porta 4200)...
:: Instala dependências se node_modules não existir
if not exist "ford-ui\node_modules" (
    echo    Instalando dependencias do frontend (primeira execucao)...
    cd ford-ui && npm install && cd ..
)
start "Ford: Angular UI (4200)" cmd /c "cd ford-ui && npm start"

echo.
echo --------------------------------------------------------
echo ✅ Servicos iniciados com sucesso!
echo --------------------------------------------------------
echo 🌐 Interface Angular:           http://localhost:4200
echo 🌐 Swagger Vehicle-Service:    http://localhost:8081/swagger-ui.html
echo 🌐 Swagger Quotation-Service:  http://localhost:8082/swagger-ui.html
echo --------------------------------------------------------
echo 📝 Para encerrar, feche as janelas de comando abertas.
echo --------------------------------------------------------
pause
