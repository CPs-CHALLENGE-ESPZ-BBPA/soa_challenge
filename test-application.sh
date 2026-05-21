#!/bin/bash
# ================================================================
#  Ford Service Flow — Roteiro de Testes Integrados
#  Testa todas as funcionalidades da API REST via linha de comando.
#  Pré-requisito: vehicle-service (:8081) e quotation-service (:8082)
#                 devem estar em execução antes de rodar este script.
# ================================================================

VEHICLE_URL="http://localhost:8081/api/vehicles"
QUOTE_URL="http://localhost:8082/api/quotes"
VIN="9BWFORD123TEST001"

# Cores
VERDE='\033[0;32m'
VERMELHO='\033[0;31m'
AMARELO='\033[1;33m'
AZUL='\033[0;34m'
CIANO='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

ERROS=0
TOTAL=0

# ── Helpers ────────────────────────────────────────────────────
linha()  { echo -e "${AZUL}────────────────────────────────────────────────────────${RESET}"; }
titulo() { echo ""; linha; echo -e "${BOLD}${CIANO}  $1${RESET}"; linha; }
info()   { echo -e "  ${AMARELO}►${RESET} $1"; }
ok()     { echo -e "  ${VERDE}${BOLD}✔ $1${RESET}"; TOTAL=$((TOTAL+1)); }
falhou() { echo -e "  ${VERMELHO}${BOLD}✘ $1${RESET}"; ERROS=$((ERROS+1)); TOTAL=$((TOTAL+1)); }

json_pretty() {
    echo "$1" | python3 -c \
      "import sys,json; print(json.dumps(json.load(sys.stdin), indent=2, ensure_ascii=False))" \
      2>/dev/null || echo "$1"
}

# Faz requisição; retorna body na var BODY e status HTTP na var STATUS
req() {
    local method=$1 url=$2 data=$3
    local raw
    if [ -n "$data" ]; then
        raw=$(curl -s -w "\n__STATUS__%{http_code}" -X "$method" "$url" \
              -H "Content-Type: application/json" -d "$data")
    else
        raw=$(curl -s -w "\n__STATUS__%{http_code}" -X "$method" "$url")
    fi
    STATUS=$(echo "$raw" | grep -o "__STATUS__[0-9]*" | cut -d_ -f3)
    BODY=$(echo "$raw" | sed 's/__STATUS__[0-9]*//')
}

campo() {
    # campo <json_string> <key>  →  imprime valor
    echo "$1" | python3 -c \
      "import sys,json; d=json.load(sys.stdin); print(d.get('$2',''))" 2>/dev/null
}

# ================================================================
echo ""
echo -e "${BOLD}${AZUL}╔══════════════════════════════════════════════════════════╗${RESET}"
echo -e "${BOLD}${AZUL}║    FORD SERVICE FLOW — ROTEIRO DE TESTES INTEGRADOS     ║${RESET}"
echo -e "${BOLD}${AZUL}╚══════════════════════════════════════════════════════════╝${RESET}"
echo ""
echo -e "  VIN utilizado nos testes : ${BOLD}$VIN${RESET}"
echo -e "  Início                   : $(date '+%d/%m/%Y %H:%M:%S')"

# ================================================================
titulo "PASSO 0 — Verificar conectividade com os serviços"
# ================================================================
info "Testando vehicle-service em :8081 ..."
req GET "$VEHICLE_URL"
if [ "$STATUS" = "200" ]; then
    ok "vehicle-service ONLINE (HTTP $STATUS)"
else
    falhou "vehicle-service não respondeu (HTTP $STATUS)"
    echo -e "  ${VERMELHO}Inicie o vehicle-service antes de executar este script.${RESET}"
    exit 1
fi

info "Testando quotation-service em :8082 ..."
req GET "$QUOTE_URL"
if [ "$STATUS" = "200" ]; then
    ok "quotation-service ONLINE (HTTP $STATUS)"
else
    falhou "quotation-service não respondeu (HTTP $STATUS)"
    echo -e "  ${VERMELHO}Inicie o quotation-service antes de executar este script.${RESET}"
    exit 1
fi

# ================================================================
titulo "PASSO 1 — Listar veículos existentes (estado inicial)"
# ================================================================
info "GET /api/vehicles — listando todos os veículos cadastrados..."
req GET "$VEHICLE_URL"
echo ""; json_pretty "$BODY"; echo ""
ok "Listagem inicial obtida (HTTP $STATUS)"

# ================================================================
titulo "PASSO 2 — Cadastrar novo veículo de teste"
# ================================================================
DADOS_V="{\"vin\":\"$VIN\",\"make\":\"Ford\",\"model\":\"Ka\",\"vehicleYear\":2022,\"currentMileage\":15000}"
info "POST /api/vehicles — VIN=$VIN | Ford Ka 2022 | 15.000 km"
req POST "$VEHICLE_URL" "$DADOS_V"
echo ""; json_pretty "$BODY"; echo ""
if [ "$STATUS" = "201" ]; then
    ok "Veículo cadastrado com sucesso (HTTP $STATUS)"
else
    falhou "Falha ao cadastrar veículo (HTTP $STATUS)"
fi

# ================================================================
titulo "PASSO 3 — Consultar veículo recém-cadastrado pelo VIN"
# ================================================================
info "GET /api/vehicles/$VIN"
req GET "$VEHICLE_URL/$VIN"
echo ""; json_pretty "$BODY"; echo ""
if [ "$STATUS" = "200" ]; then
    ok "Veículo encontrado (HTTP $STATUS)"
else
    falhou "Veículo não encontrado (HTTP $STATUS)"
fi

# ================================================================
titulo "PASSO 4 — Editar veículo (quilometragem: 15.000 → 25.000 km)"
# ================================================================
DADOS_EDIT="{\"vin\":\"$VIN\",\"make\":\"Ford\",\"model\":\"Ka\",\"vehicleYear\":2022,\"currentMileage\":25000}"
info "PUT /api/vehicles/$VIN — atualizando currentMileage para 25000"
req PUT "$VEHICLE_URL/$VIN" "$DADOS_EDIT"
echo ""; json_pretty "$BODY"; echo ""
if [ "$STATUS" = "200" ]; then
    KM=$(campo "$BODY" "currentMileage")
    ok "Veículo atualizado (HTTP $STATUS) — currentMileage = $KM km"
else
    falhou "Falha ao atualizar veículo (HTTP $STATUS)"
fi

# ================================================================
titulo "PASSO 5 — Confirmar edição consultando o veículo novamente"
# ================================================================
info "GET /api/vehicles/$VIN — verificando se o km foi persistido..."
req GET "$VEHICLE_URL/$VIN"
echo ""; json_pretty "$BODY"; echo ""
KM=$(campo "$BODY" "currentMileage")
if [ "$KM" = "25000" ]; then
    ok "Edição confirmada — currentMileage = $KM km (HTTP $STATUS)"
else
    falhou "Quilometragem incorreta após edição — currentMileage = '$KM'"
fi

# ================================================================
titulo "PASSO 6 — Remover veículo"
# ================================================================
info "DELETE /api/vehicles/$VIN"
req DELETE "$VEHICLE_URL/$VIN"
echo ""
if [ "$STATUS" = "204" ]; then
    ok "Veículo removido com sucesso (HTTP $STATUS — No Content)"
else
    falhou "Falha ao remover veículo (HTTP $STATUS)"
fi

# ================================================================
titulo "PASSO 7 — Tentar consultar veículo removido (HTTP 404 esperado)"
# ================================================================
info "GET /api/vehicles/$VIN — deve retornar 404 após remoção"
req GET "$VEHICLE_URL/$VIN"
echo ""; json_pretty "$BODY"; echo ""
if [ "$STATUS" = "404" ]; then
    ok "Tratamento de erro correto — HTTP 404 retornado conforme esperado"
else
    falhou "Comportamento inesperado — esperado 404, recebido $STATUS"
fi

# ================================================================
titulo "PASSO 8 — Re-cadastrar veículo para os testes de orçamento"
# ================================================================
info "POST /api/vehicles — re-inserindo o mesmo VIN no sistema"
req POST "$VEHICLE_URL" "$DADOS_EDIT"
echo ""; json_pretty "$BODY"; echo ""
if [ "$STATUS" = "201" ]; then
    ok "Veículo re-cadastrado com sucesso (HTTP $STATUS)"
else
    falhou "Falha ao re-cadastrar veículo (HTTP $STATUS)"
fi

# ================================================================
titulo "PASSO 9 — Gerar orçamento: Troca de Óleo (R\$ 250,00)"
# ================================================================
info "POST /api/quotes?vin=$VIN&serviceName=TROCA_OLEO"
info "O quotation-service consultará o vehicle-service para validar o VIN (integração SOA)"
req POST "$QUOTE_URL?vin=$VIN&serviceName=TROCA_OLEO"
echo ""; json_pretty "$BODY"; echo ""
if [ "$STATUS" = "200" ]; then
    QUOTE_ID_1=$(campo "$BODY" "id")
    PRECO=$(campo "$BODY" "totalPrice")
    ok "Orçamento #$QUOTE_ID_1 criado — TROCA_OLEO | R\$ $PRECO (HTTP $STATUS)"
else
    falhou "Falha ao criar orçamento (HTTP $STATUS)"
    QUOTE_ID_1=1
fi

# ================================================================
titulo "PASSO 10 — Gerar orçamento: Revisão Completa (R\$ 600,00)"
# ================================================================
info "POST /api/quotes?vin=$VIN&serviceName=REVISAO_COMPLETA"
req POST "$QUOTE_URL?vin=$VIN&serviceName=REVISAO_COMPLETA"
echo ""; json_pretty "$BODY"; echo ""
if [ "$STATUS" = "200" ]; then
    QUOTE_ID_2=$(campo "$BODY" "id")
    PRECO=$(campo "$BODY" "totalPrice")
    ok "Orçamento #$QUOTE_ID_2 criado — REVISAO_COMPLETA | R\$ $PRECO (HTTP $STATUS)"
else
    falhou "Falha ao criar orçamento (HTTP $STATUS)"
    QUOTE_ID_2=2
fi

# ================================================================
titulo "PASSO 11 — Listar todos os orçamentos"
# ================================================================
info "GET /api/quotes — listando todos os orçamentos ativos..."
req GET "$QUOTE_URL"
echo ""; json_pretty "$BODY"; echo ""
ok "Listagem de orçamentos obtida (HTTP $STATUS)"

# ================================================================
titulo "PASSO 12 — Aprovar orçamento #$QUOTE_ID_1 (status: OPEN → APPROVED)"
# ================================================================
info "PUT /api/quotes/$QUOTE_ID_1?status=APPROVED"
req PUT "$QUOTE_URL/$QUOTE_ID_1?status=APPROVED"
echo ""; json_pretty "$BODY"; echo ""
if [ "$STATUS" = "200" ]; then
    ST=$(campo "$BODY" "status")
    ok "Orçamento #$QUOTE_ID_1 atualizado para '$ST' (HTTP $STATUS)"
else
    falhou "Falha ao atualizar status (HTTP $STATUS)"
fi

# ================================================================
titulo "PASSO 13 — Expirar orçamento #$QUOTE_ID_2 (status: OPEN → EXPIRED)"
# ================================================================
info "PUT /api/quotes/$QUOTE_ID_2?status=EXPIRED"
req PUT "$QUOTE_URL/$QUOTE_ID_2?status=EXPIRED"
echo ""; json_pretty "$BODY"; echo ""
if [ "$STATUS" = "200" ]; then
    ST=$(campo "$BODY" "status")
    ok "Orçamento #$QUOTE_ID_2 atualizado para '$ST' (HTTP $STATUS)"
else
    falhou "Falha ao atualizar status (HTTP $STATUS)"
fi

# ================================================================
titulo "PASSO 14 — Remover orçamento #$QUOTE_ID_2"
# ================================================================
info "DELETE /api/quotes/$QUOTE_ID_2"
req DELETE "$QUOTE_URL/$QUOTE_ID_2"
echo ""
if [ "$STATUS" = "204" ]; then
    ok "Orçamento #$QUOTE_ID_2 removido com sucesso (HTTP $STATUS — No Content)"
else
    falhou "Falha ao remover orçamento (HTTP $STATUS)"
fi

# ================================================================
titulo "PASSO 15 — Testar integração SOA: orçamento com VIN inválido (404 esperado)"
# ================================================================
VIN_INVALIDO="VIN_INEXISTENTE_XYZ"
info "POST /api/quotes?vin=$VIN_INVALIDO&serviceName=TROCA_OLEO"
info "Demonstra que o quotation-service rejeita VINs não cadastrados no vehicle-service"
req POST "$QUOTE_URL?vin=$VIN_INVALIDO&serviceName=TROCA_OLEO"
echo ""; json_pretty "$BODY"; echo ""
if [ "$STATUS" = "404" ]; then
    ok "Integração SOA validada — VIN inválido recusado com HTTP 404 conforme esperado"
else
    falhou "Comportamento inesperado — esperado 404, recebido $STATUS"
fi

# ================================================================
titulo "PASSO 16 — Estado final: veículos cadastrados"
# ================================================================
info "GET /api/vehicles — snapshot final do cadastro de veículos"
req GET "$VEHICLE_URL"
echo ""; json_pretty "$BODY"; echo ""
ok "Estado final dos veículos exibido"

# ================================================================
titulo "PASSO 17 — Estado final: orçamentos ativos"
# ================================================================
info "GET /api/quotes — snapshot final dos orçamentos"
req GET "$QUOTE_URL"
echo ""; json_pretty "$BODY"; echo ""
ok "Estado final dos orçamentos exibido"

# ================================================================
# RESUMO
# ================================================================
echo ""
echo -e "${BOLD}${AZUL}╔══════════════════════════════════════════════════════════╗${RESET}"
echo -e "${BOLD}${AZUL}║                     RESUMO DOS TESTES                   ║${RESET}"
echo -e "${BOLD}${AZUL}╚══════════════════════════════════════════════════════════╝${RESET}"
echo ""
echo -e "  Total de verificações : ${BOLD}$TOTAL${RESET}"
echo -e "  Passou                : ${VERDE}${BOLD}$((TOTAL - ERROS))${RESET}"
echo -e "  Falhou                : ${VERMELHO}${BOLD}$ERROS${RESET}"
echo ""
if [ "$ERROS" = "0" ]; then
    echo -e "${VERDE}${BOLD}  ✔  TODOS OS TESTES PASSARAM — SISTEMA FUNCIONANDO CORRETAMENTE${RESET}"
else
    echo -e "${VERMELHO}${BOLD}  ✘  $ERROS VERIFICAÇÃO(ÕES) FALHARAM — REVISE OS LOGS ACIMA${RESET}"
fi
echo ""
echo -e "  Concluído em : $(date '+%d/%m/%Y %H:%M:%S')"
echo ""
