@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul 2>&1

:: ================================================================
::  Ford Service Flow -- Roteiro de Testes Integrados
::  Testa todas as funcionalidades da API REST via linha de comando.
::  Pre-requisito: vehicle-service (:8081) e quotation-service (:8082)
::                 devem estar em execucao antes de rodar este script.
:: ================================================================

set VEHICLE_URL=http://localhost:8081/api/vehicles
set QUOTE_URL=http://localhost:8082/api/quotes
set VIN=9BWFORD123TEST001
set TEMPFILE=%TEMP%\ford_test_resp.json
set ERROS=0
set TOTAL=0
set QUOTE_ID_1=1
set QUOTE_ID_2=2

echo.
echo ============================================================
echo    FORD SERVICE FLOW -- ROTEIRO DE TESTES INTEGRADOS
echo ============================================================
echo.
echo   VIN utilizado nos testes : %VIN%
echo   Inicio                   : %DATE% %TIME%
echo.

:: ================================================================
call :titulo "PASSO 0 -- Verificar conectividade com os servicos"
:: ================================================================

echo   [^>] Testando vehicle-service em :8081 ...
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" "%VEHICLE_URL%"') do set STATUS=%%s
if "!STATUS!"=="200" (
    call :ok "vehicle-service ONLINE (HTTP 200)"
) else (
    call :falhou "vehicle-service nao respondeu (HTTP !STATUS!)"
    echo   Inicie o vehicle-service antes de executar este script.
    goto :fim
)

echo   [^>] Testando quotation-service em :8082 ...
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" "%QUOTE_URL%"') do set STATUS=%%s
if "!STATUS!"=="200" (
    call :ok "quotation-service ONLINE (HTTP 200)"
) else (
    call :falhou "quotation-service nao respondeu (HTTP !STATUS!)"
    echo   Inicie o quotation-service antes de executar este script.
    goto :fim
)

:: ================================================================
call :titulo "PASSO 1 -- Listar veiculos existentes (estado inicial)"
:: ================================================================
echo   [^>] GET /api/vehicles -- listando todos os veiculos cadastrados...
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" "%VEHICLE_URL%"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
call :ok "Listagem inicial obtida (HTTP !STATUS!)"

:: ================================================================
call :titulo "PASSO 2 -- Cadastrar novo veiculo de teste"
:: ================================================================
echo   [^>] POST /api/vehicles -- VIN=%VIN% ^| Ford Ka 2022 ^| 15.000 km
set DADOS={"vin":"%VIN%","make":"Ford","model":"Ka","vehicleYear":2022,"currentMileage":15000}
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" -X POST "%VEHICLE_URL%" -H "Content-Type: application/json" -d "%DADOS%"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
if "!STATUS!"=="201" (
    call :ok "Veiculo cadastrado com sucesso (HTTP !STATUS!)"
) else (
    call :falhou "Falha ao cadastrar veiculo (HTTP !STATUS!)"
)

:: ================================================================
call :titulo "PASSO 3 -- Consultar veiculo recem-cadastrado pelo VIN"
:: ================================================================
echo   [^>] GET /api/vehicles/%VIN%
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" "%VEHICLE_URL%/%VIN%"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
if "!STATUS!"=="200" (
    call :ok "Veiculo encontrado (HTTP !STATUS!)"
) else (
    call :falhou "Veiculo nao encontrado (HTTP !STATUS!)"
)

:: ================================================================
call :titulo "PASSO 4 -- Editar veiculo (quilometragem: 15.000 -> 25.000 km)"
:: ================================================================
echo   [^>] PUT /api/vehicles/%VIN% -- atualizando currentMileage para 25000
set DADOS_EDIT={"vin":"%VIN%","make":"Ford","model":"Ka","vehicleYear":2022,"currentMileage":25000}
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" -X PUT "%VEHICLE_URL%/%VIN%" -H "Content-Type: application/json" -d "%DADOS_EDIT%"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
if "!STATUS!"=="200" (
    for /f "delims=" %%k in ('powershell -NoProfile -Command "(Get-Content \"%TEMPFILE%\" | ConvertFrom-Json).currentMileage"') do set KM=%%k
    call :ok "Veiculo atualizado (HTTP !STATUS!) -- currentMileage = !KM! km"
) else (
    call :falhou "Falha ao atualizar veiculo (HTTP !STATUS!)"
)

:: ================================================================
call :titulo "PASSO 5 -- Confirmar edicao consultando o veiculo novamente"
:: ================================================================
echo   [^>] GET /api/vehicles/%VIN% -- verificando se o km foi persistido...
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" "%VEHICLE_URL%/%VIN%"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
for /f "delims=" %%k in ('powershell -NoProfile -Command "(Get-Content \"%TEMPFILE%\" | ConvertFrom-Json).currentMileage"') do set KM=%%k
if "!KM!"=="25000" (
    call :ok "Edicao confirmada -- currentMileage = !KM! km (HTTP !STATUS!)"
) else (
    call :falhou "Quilometragem incorreta apos edicao -- currentMileage = !KM!"
)

:: ================================================================
call :titulo "PASSO 6 -- Remover veiculo"
:: ================================================================
echo   [^>] DELETE /api/vehicles/%VIN%
for /f %%s in ('curl -s -o NUL -w "%%{http_code}" -X DELETE "%VEHICLE_URL%/%VIN%"') do set STATUS=%%s
echo.
if "!STATUS!"=="204" (
    call :ok "Veiculo removido com sucesso (HTTP !STATUS! -- No Content)"
) else (
    call :falhou "Falha ao remover veiculo (HTTP !STATUS!)"
)

:: ================================================================
call :titulo "PASSO 7 -- Tentar consultar veiculo removido (HTTP 404 esperado)"
:: ================================================================
echo   [^>] GET /api/vehicles/%VIN% -- deve retornar 404 apos remocao
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" "%VEHICLE_URL%/%VIN%"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
if "!STATUS!"=="404" (
    call :ok "Tratamento de erro correto -- HTTP 404 retornado conforme esperado"
) else (
    call :falhou "Comportamento inesperado -- esperado 404, recebido !STATUS!"
)

:: ================================================================
call :titulo "PASSO 8 -- Re-cadastrar veiculo para os testes de orcamento"
:: ================================================================
echo   [^>] POST /api/vehicles -- re-inserindo o mesmo VIN no sistema
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" -X POST "%VEHICLE_URL%" -H "Content-Type: application/json" -d "%DADOS_EDIT%"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
if "!STATUS!"=="201" (
    call :ok "Veiculo re-cadastrado com sucesso (HTTP !STATUS!)"
) else (
    call :falhou "Falha ao re-cadastrar veiculo (HTTP !STATUS!)"
)

:: ================================================================
call :titulo "PASSO 9 -- Gerar orcamento: Troca de Oleo (R$ 250,00)"
:: ================================================================
echo   [^>] POST /api/quotes?vin=%VIN%^&serviceName=TROCA_OLEO
echo   [^>] O quotation-service consultara o vehicle-service para validar o VIN (integracao SOA)
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" -X POST "%QUOTE_URL%?vin=%VIN%&serviceName=TROCA_OLEO"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
if "!STATUS!"=="200" (
    for /f "delims=" %%i in ('powershell -NoProfile -Command "(Get-Content \"%TEMPFILE%\" | ConvertFrom-Json).id"') do set QUOTE_ID_1=%%i
    for /f "delims=" %%p in ('powershell -NoProfile -Command "(Get-Content \"%TEMPFILE%\" | ConvertFrom-Json).totalPrice"') do set PRECO=%%p
    call :ok "Orcamento #!QUOTE_ID_1! criado -- TROCA_OLEO | R$ !PRECO! (HTTP !STATUS!)"
) else (
    call :falhou "Falha ao criar orcamento (HTTP !STATUS!)"
)

:: ================================================================
call :titulo "PASSO 10 -- Gerar orcamento: Revisao Completa (R$ 600,00)"
:: ================================================================
echo   [^>] POST /api/quotes?vin=%VIN%^&serviceName=REVISAO_COMPLETA
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" -X POST "%QUOTE_URL%?vin=%VIN%&serviceName=REVISAO_COMPLETA"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
if "!STATUS!"=="200" (
    for /f "delims=" %%i in ('powershell -NoProfile -Command "(Get-Content \"%TEMPFILE%\" | ConvertFrom-Json).id"') do set QUOTE_ID_2=%%i
    for /f "delims=" %%p in ('powershell -NoProfile -Command "(Get-Content \"%TEMPFILE%\" | ConvertFrom-Json).totalPrice"') do set PRECO=%%p
    call :ok "Orcamento #!QUOTE_ID_2! criado -- REVISAO_COMPLETA | R$ !PRECO! (HTTP !STATUS!)"
) else (
    call :falhou "Falha ao criar orcamento (HTTP !STATUS!)"
)

:: ================================================================
call :titulo "PASSO 11 -- Listar todos os orcamentos"
:: ================================================================
echo   [^>] GET /api/quotes -- listando todos os orcamentos ativos...
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" "%QUOTE_URL%"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
call :ok "Listagem de orcamentos obtida (HTTP !STATUS!)"

:: ================================================================
call :titulo "PASSO 12 -- Aprovar orcamento #%QUOTE_ID_1% (status: OPEN -> APPROVED)"
:: ================================================================
echo   [^>] PUT /api/quotes/!QUOTE_ID_1!?status=APPROVED
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" -X PUT "%QUOTE_URL%/!QUOTE_ID_1!?status=APPROVED"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
if "!STATUS!"=="200" (
    for /f "delims=" %%t in ('powershell -NoProfile -Command "(Get-Content \"%TEMPFILE%\" | ConvertFrom-Json).status"') do set ST=%%t
    call :ok "Orcamento #!QUOTE_ID_1! atualizado para '!ST!' (HTTP !STATUS!)"
) else (
    call :falhou "Falha ao atualizar status (HTTP !STATUS!)"
)

:: ================================================================
call :titulo "PASSO 13 -- Expirar orcamento #%QUOTE_ID_2% (status: OPEN -> EXPIRED)"
:: ================================================================
echo   [^>] PUT /api/quotes/!QUOTE_ID_2!?status=EXPIRED
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" -X PUT "%QUOTE_URL%/!QUOTE_ID_2!?status=EXPIRED"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
if "!STATUS!"=="200" (
    for /f "delims=" %%t in ('powershell -NoProfile -Command "(Get-Content \"%TEMPFILE%\" | ConvertFrom-Json).status"') do set ST=%%t
    call :ok "Orcamento #!QUOTE_ID_2! atualizado para '!ST!' (HTTP !STATUS!)"
) else (
    call :falhou "Falha ao atualizar status (HTTP !STATUS!)"
)

:: ================================================================
call :titulo "PASSO 14 -- Remover orcamento #%QUOTE_ID_2%"
:: ================================================================
echo   [^>] DELETE /api/quotes/!QUOTE_ID_2!
for /f %%s in ('curl -s -o NUL -w "%%{http_code}" -X DELETE "%QUOTE_URL%/!QUOTE_ID_2!"') do set STATUS=%%s
echo.
if "!STATUS!"=="204" (
    call :ok "Orcamento #!QUOTE_ID_2! removido com sucesso (HTTP !STATUS! -- No Content)"
) else (
    call :falhou "Falha ao remover orcamento (HTTP !STATUS!)"
)

:: ================================================================
call :titulo "PASSO 15 -- Testar integracao SOA: orcamento com VIN invalido (404 esperado)"
:: ================================================================
set VIN_INVALIDO=VIN_INEXISTENTE_XYZ
echo   [^>] POST /api/quotes?vin=!VIN_INVALIDO!^&serviceName=TROCA_OLEO
echo   [^>] Demonstra que o quotation-service rejeita VINs nao cadastrados no vehicle-service
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" -X POST "%QUOTE_URL%?vin=!VIN_INVALIDO!&serviceName=TROCA_OLEO"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
if "!STATUS!"=="404" (
    call :ok "Integracao SOA validada -- VIN invalido recusado com HTTP 404 conforme esperado"
) else (
    call :falhou "Comportamento inesperado -- esperado 404, recebido !STATUS!"
)

:: ================================================================
call :titulo "PASSO 16 -- Estado final: veiculos cadastrados"
:: ================================================================
echo   [^>] GET /api/vehicles -- snapshot final do cadastro de veiculos
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" "%VEHICLE_URL%"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
call :ok "Estado final dos veiculos exibido"

:: ================================================================
call :titulo "PASSO 17 -- Estado final: orcamentos ativos"
:: ================================================================
echo   [^>] GET /api/quotes -- snapshot final dos orcamentos
for /f %%s in ('curl -s -o "%TEMPFILE%" -w "%%{http_code}" "%QUOTE_URL%"') do set STATUS=%%s
echo.
call :mostrar_json
echo.
call :ok "Estado final dos orcamentos exibido"

:fim
:: ================================================================
:: RESUMO
:: ================================================================
set /a PASSOU=!TOTAL!-!ERROS!
echo.
echo ============================================================
echo    RESUMO DOS TESTES
echo ============================================================
echo.
echo   Total de verificacoes : !TOTAL!
echo   Passou                : !PASSOU!
echo   Falhou                : !ERROS!
echo.
if "!ERROS!"=="0" (
    echo   [OK] TODOS OS TESTES PASSARAM -- SISTEMA FUNCIONANDO CORRETAMENTE
) else (
    echo   [ERRO] !ERROS! VERIFICACAO(OES) FALHARAM -- REVISE OS LOGS ACIMA
)
echo.
echo   Concluido em : %DATE% %TIME%
echo.
if exist "%TEMPFILE%" del "%TEMPFILE%"
pause
goto :eof

:: ================================================================
:: Sub-rotinas
:: ================================================================
:titulo
echo.
echo --------------------------------------------------------
echo   %~1
echo --------------------------------------------------------
goto :eof

:ok
echo   [OK] %~1
set /a TOTAL=!TOTAL!+1
goto :eof

:falhou
echo   [ERRO] %~1
set /a ERROS=!ERROS!+1
set /a TOTAL=!TOTAL!+1
goto :eof

:mostrar_json
powershell -NoProfile -Command ^
  "try { Get-Content '%TEMPFILE%' | ConvertFrom-Json | ConvertTo-Json -Depth 10 } catch { Get-Content '%TEMPFILE%' }"
goto :eof
