#!/bin/bash

# Ford Service Flow - Starter Script
# Este script inicia os dois microsserviços em background e exibe os links do Swagger.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOG_DIR="$SCRIPT_DIR/logs"
mkdir -p "$LOG_DIR"

echo "--------------------------------------------------------"
echo "Iniciando Ford Service Flow (SOA Architecture)"
echo "--------------------------------------------------------"

# Verificar se o Maven está instalado
if ! command -v mvn &> /dev/null; then
    echo "Erro: Maven nao encontrado. Por favor, instale o Maven para continuar."
    exit 1
fi

# Verificar se o Node/npm está instalado
if ! command -v npm &> /dev/null; then
    echo "Erro: npm nao encontrado. Por favor, instale o Node.js para continuar."
    exit 1
fi

# Função para aguardar um serviço ficar disponível
wait_for_port() {
    local port=$1
    local name=$2
    local max_wait=90
    local elapsed=0
    echo -n "Aguardando $name na porta $port."
    while ! curl -s "http://localhost:$port/actuator/health" > /dev/null 2>&1 && \
          ! curl -s "http://localhost:$port/swagger-ui/index.html" > /dev/null 2>&1; do
        if [ $elapsed -ge $max_wait ]; then
            echo ""
            echo "ERRO: $name nao subiu em ${max_wait}s. Veja o log: $LOG_DIR/${name}.log"
            return 1
        fi
        sleep 2
        elapsed=$((elapsed + 2))
        echo -n "."
    done
    echo " OK (${elapsed}s)"
    return 0
}

echo "1/3 Iniciando Vehicle-Service (Porta 8081)..."
setsid bash -c "cd \"$SCRIPT_DIR/vehicle-service\" && mvn spring-boot:run" \
    > "$LOG_DIR/vehicle-service.log" 2>&1 &
VEHICLE_PID=$!

echo "2/3 Iniciando Quotation-Service (Porta 8082)..."
setsid bash -c "cd \"$SCRIPT_DIR/quotation-service\" && mvn spring-boot:run" \
    > "$LOG_DIR/quotation-service.log" 2>&1 &
QUOTE_PID=$!

echo ""

wait_for_port 8081 "vehicle-service" || { kill $VEHICLE_PID $QUOTE_PID 2>/dev/null; exit 1; }
wait_for_port 8082 "quotation-service" || { kill $VEHICLE_PID $QUOTE_PID 2>/dev/null; exit 1; }

echo ""
echo "3/3 Iniciando Interface Angular (Porta 4200)..."
# Instala dependências se node_modules não existir
if [ ! -d "$SCRIPT_DIR/ford-ui/node_modules" ]; then
    echo "   Instalando dependencias do frontend (primeira execucao)..."
    npm install --prefix "$SCRIPT_DIR/ford-ui" > "$LOG_DIR/ford-ui-install.log" 2>&1
fi
setsid bash -c "cd \"$SCRIPT_DIR/ford-ui\" && npm start" \
    > "$LOG_DIR/ford-ui.log" 2>&1 &
UI_PID=$!

echo ""
echo "--------------------------------------------------------"
echo "Servicos iniciados com sucesso!"
echo "--------------------------------------------------------"
echo "Interface Angular:           http://localhost:4200"
echo "Swagger Vehicle-Service:    http://localhost:8081/swagger-ui/index.html"
echo "Swagger Quotation-Service:  http://localhost:8082/swagger-ui/index.html"
echo "H2 Console Vehicle-Service: http://localhost:8081/h2-console"
echo "H2 Console Quotation-Service: http://localhost:8082/h2-console"
echo "--------------------------------------------------------"
echo "Logs em: $LOG_DIR/"
echo "Pressione [CTRL+C] para encerrar os servicos"
echo "--------------------------------------------------------"

# Mantém o script rodando para capturar o CTRL+C
trap "echo ''; echo 'Encerrando servicos...'; kill $VEHICLE_PID $QUOTE_PID $UI_PID 2>/dev/null; echo 'Servicos encerrados.'; exit 0" INT TERM
wait $VEHICLE_PID $QUOTE_PID $UI_PID
