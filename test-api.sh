#!/bin/bash
# Script de Teste Automatizado - WakeCommerce API (Linux/Mac)
# Execute: chmod +x test-api.sh && ./test-api.sh

BASE_URL="${1:-http://localhost:5000}"
API_URL="$BASE_URL/api/products"

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Contadores
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

print_header() {
    echo -e "\n${CYAN}================================================${NC}"
    echo -e "${CYAN} $1${NC}"
    echo -e "${CYAN}================================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}? $1${NC}"
    ((PASSED_TESTS++))
    ((TOTAL_TESTS++))
}

print_error() {
    echo -e "${RED}? $1${NC}"
    ((FAILED_TESTS++))
    ((TOTAL_TESTS++))
}

print_warning() {
    echo -e "${YELLOW}? $1${NC}"
}

echo -e "${CYAN}"
cat << "EOF"
??????????????????????????????????????????????????????????????
?  ?
?   WakeCommerce API - Suite de Testes Automatizada         ?
?        ?
??????????????????????????????????????????????????????????????
EOF
echo -e "${NC}"

echo -e "URL Base: $BASE_URL"
echo -e "Iniciando testes em: $(date '+%Y-%m-%d %H:%M:%S')\n"

# ====================================================================================
# TESTE 1: CRIAR PRODUTOS
# ====================================================================================

print_header "TESTE 1: Criar Produtos"

declare -a PRODUCT_IDS=()

# Produto 1: Notebook
RESPONSE=$(curl -s -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{"name":"Notebook Dell Inspiron 15","stock":25,"price":3500.00}' \
  -w "\n%{http_code}")

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" == "201" ]; then
    PRODUCT_ID=$(echo "$BODY" | grep -o '"id":[0-9]*' | grep -o '[0-9]*')
    PRODUCT_IDS+=("$PRODUCT_ID")
    print_success "Notebook criado (ID: $PRODUCT_ID)"
else
    print_error "Falha ao criar Notebook (HTTP $HTTP_CODE)"
fi

# Produto 2: Mouse
RESPONSE=$(curl -s -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{"name":"Mouse Gamer Logitech G502","stock":100,"price":350.50}' \
  -w "\n%{http_code}")

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" == "201" ]; then
    PRODUCT_ID=$(echo "$BODY" | grep -o '"id":[0-9]*' | grep -o '[0-9]*')
    PRODUCT_IDS+=("$PRODUCT_ID")
    print_success "Mouse criado (ID: $PRODUCT_ID)"
else
    print_error "Falha ao criar Mouse (HTTP $HTTP_CODE)"
fi

# Produto 3: Teclado
RESPONSE=$(curl -s -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{"name":"Teclado Mecânico HyperX Alloy","stock":50,"price":599.99}' \
  -w "\n%{http_code}")

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" == "201" ]; then
    PRODUCT_ID=$(echo "$BODY" | grep -o '"id":[0-9]*' | grep -o '[0-9]*')
    PRODUCT_IDS+=("$PRODUCT_ID")
    print_success "Teclado criado (ID: $PRODUCT_ID)"
else
    print_error "Falha ao criar Teclado (HTTP $HTTP_CODE)"
fi

# Produto 4: Monitor
RESPONSE=$(curl -s -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{"name":"Monitor LG 27 4K UltraHD","stock":15,"price":1899.00}' \
  -w "\n%{http_code}")

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" == "201" ]; then
    PRODUCT_ID=$(echo "$BODY" | grep -o '"id":[0-9]*' | grep -o '[0-9]*')
    PRODUCT_IDS+=("$PRODUCT_ID")
 print_success "Monitor criado (ID: $PRODUCT_ID)"
else
    print_error "Falha ao criar Monitor (HTTP $HTTP_CODE)"
fi

# Produto 5: Webcam
RESPONSE=$(curl -s -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{"name":"Webcam Logitech C920 Full HD","stock":75,"price":450.00}' \
  -w "\n%{http_code}")

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" == "201" ]; then
    PRODUCT_ID=$(echo "$BODY" | grep -o '"id":[0-9]*' | grep -o '[0-9]*')
    PRODUCT_IDS+=("$PRODUCT_ID")
    print_success "Webcam criada (ID: $PRODUCT_ID)"
else
    print_error "Falha ao criar Webcam (HTTP $HTTP_CODE)"
fi

echo -e "\nTotal de produtos criados: ${#PRODUCT_IDS[@]}"

# ====================================================================================
# TESTE 2: LISTAR TODOS OS PRODUTOS
# ====================================================================================

print_header "TESTE 2: Listar Todos os Produtos"

RESPONSE=$(curl -s -X GET "$API_URL" -w "\n%{http_code}")
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" == "200" ]; then
    COUNT=$(echo "$BODY" | grep -o '"id":' | wc -l)
    print_success "Produtos listados: $COUNT"
else
    print_error "Falha ao listar produtos (HTTP $HTTP_CODE)"
fi

# ====================================================================================
# TESTE 3: BUSCAR POR ID
# ====================================================================================

print_header "TESTE 3: Buscar Produto por ID"

if [ ${#PRODUCT_IDS[@]} -gt 0 ]; then
    FIRST_ID=${PRODUCT_IDS[0]}
    RESPONSE=$(curl -s -X GET "$API_URL/$FIRST_ID" -w "\n%{http_code}")
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    
    if [ "$HTTP_CODE" == "200" ]; then
        print_success "Produto encontrado (ID: $FIRST_ID)"
    else
        print_error "Produto não encontrado (HTTP $HTTP_CODE)"
    fi
fi

# ====================================================================================
# TESTE 4: BUSCAR COM FILTRO
# ====================================================================================

print_header "TESTE 4: Buscar com Filtro de Nome"

RESPONSE=$(curl -s -X GET "$API_URL?searchTerm=Mouse" -w "\n%{http_code}")
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" == "200" ]; then
    COUNT=$(echo "$BODY" | grep -o '"id":' | wc -l)
    print_success "Produtos encontrados com 'Mouse': $COUNT"
else
    print_error "Falha na busca com filtro (HTTP $HTTP_CODE)"
fi

# ====================================================================================
# TESTE 5: ORDENAÇÃO
# ====================================================================================

print_header "TESTE 5: Testes de Ordenação"

# Ordenar por nome
RESPONSE=$(curl -s -X GET "$API_URL?orderBy=name" -w "\n%{http_code}")
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)

if [ "$HTTP_CODE" == "200" ]; then
    print_success "Ordenação por nome: OK"
else
    print_error "Falha na ordenação por nome (HTTP $HTTP_CODE)"
fi

# Ordenar por preço (desc)
RESPONSE=$(curl -s -X GET "$API_URL?orderBy=price_desc" -w "\n%{http_code}")
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)

if [ "$HTTP_CODE" == "200" ]; then
    print_success "Ordenação por preço (desc): OK"
else
    print_error "Falha na ordenação por preço (HTTP $HTTP_CODE)"
fi

# Ordenar por estoque
RESPONSE=$(curl -s -X GET "$API_URL?orderBy=stock" -w "\n%{http_code}")
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)

if [ "$HTTP_CODE" == "200" ]; then
    print_success "Ordenação por estoque: OK"
else
    print_error "Falha na ordenação por estoque (HTTP $HTTP_CODE)"
fi

# ====================================================================================
# TESTE 6: ATUALIZAR PRODUTO
# ====================================================================================

print_header "TESTE 6: Atualizar Produto"

if [ ${#PRODUCT_IDS[@]} -gt 0 ]; then
    FIRST_ID=${PRODUCT_IDS[0]}
    RESPONSE=$(curl -s -X PUT "$API_URL/$FIRST_ID" \
      -H "Content-Type: application/json" \
      -d '{"name":"Notebook Dell Inspiron 15 - ATUALIZADO","stock":30,"price":3200.00}' \
      -w "\n%{http_code}")
    
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    
    if [ "$HTTP_CODE" == "200" ]; then
    print_success "Produto atualizado (ID: $FIRST_ID)"
    else
        print_error "Falha ao atualizar produto (HTTP $HTTP_CODE)"
    fi
fi

# ====================================================================================
# TESTE 7: VALIDAÇÕES DE ERRO
# ====================================================================================

print_header "TESTE 7: Validações de Erro"

# Teste 7.1: Nome vazio
echo "7.1. Criar produto com nome vazio..."
RESPONSE=$(curl -s -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{"name":"","stock":10,"price":100.00}' \
  -w "\n%{http_code}")

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)

if [ "$HTTP_CODE" == "400" ]; then
    print_success "Validação OK: Nome vazio foi rejeitado"
else
    print_error "ERRO: Nome vazio foi aceito (HTTP $HTTP_CODE)"
fi

# Teste 7.2: Preço negativo
echo "7.2. Criar produto com preço negativo..."
RESPONSE=$(curl -s -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{"name":"Produto Teste","stock":10,"price":-50.00}' \
  -w "\n%{http_code}")

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)

if [ "$HTTP_CODE" == "400" ]; then
    print_success "Validação OK: Preço negativo foi rejeitado"
else
    print_error "ERRO: Preço negativo foi aceito (HTTP $HTTP_CODE)"
fi

# Teste 7.3: Estoque negativo
echo "7.3. Criar produto com estoque negativo..."
RESPONSE=$(curl -s -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{"name":"Produto Teste","stock":-5,"price":100.00}' \
  -w "\n%{http_code}")

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)

if [ "$HTTP_CODE" == "400" ]; then
    print_success "Validação OK: Estoque negativo foi rejeitado"
else
    print_error "ERRO: Estoque negativo foi aceito (HTTP $HTTP_CODE)"
fi

# Teste 7.4: ID inexistente
echo "7.4. Buscar produto com ID inexistente..."
RESPONSE=$(curl -s -X GET "$API_URL/99999" -w "\n%{http_code}")
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)

if [ "$HTTP_CODE" == "404" ]; then
    print_success "Validação OK: ID inexistente retornou 404"
else
    print_error "ERRO: ID inexistente não retornou 404 (HTTP $HTTP_CODE)"
fi

# ====================================================================================
# TESTE 8: DELETAR PRODUTO
# ====================================================================================

print_header "TESTE 8: Deletar Produto"

if [ ${#PRODUCT_IDS[@]} -gt 0 ]; then
    FIRST_ID=${PRODUCT_IDS[0]}
    RESPONSE=$(curl -s -X DELETE "$API_URL/$FIRST_ID" -w "\n%{http_code}")
  HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    
    if [ "$HTTP_CODE" == "204" ]; then
        print_success "Produto deletado (ID: $FIRST_ID)"
        
        # Verificar se foi realmente deletado
      RESPONSE=$(curl -s -X GET "$API_URL/$FIRST_ID" -w "\n%{http_code}")
        HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
   
        if [ "$HTTP_CODE" == "404" ]; then
        print_success "Confirmado: Produto não existe mais"
      else
            print_warning "AVISO: Produto ainda pode ser encontrado"
        fi
    else
        print_error "Falha ao deletar produto (HTTP $HTTP_CODE)"
    fi
fi

# ====================================================================================
# RELATÓRIO FINAL
# ====================================================================================

print_header "RELATÓRIO FINAL"

SUCCESS_RATE=0
if [ $TOTAL_TESTS -gt 0 ]; then
    SUCCESS_RATE=$((PASSED_TESTS * 100 / TOTAL_TESTS))
fi

echo -e "Total de Testes: $TOTAL_TESTS"
echo -e "${GREEN}Testes Passaram: $PASSED_TESTS${NC}"
echo -e "${RED}Testes Falharam: $FAILED_TESTS${NC}"
echo -e "Taxa de Sucesso: $SUCCESS_RATE%"

echo -e "\n${CYAN}================================================${NC}"
echo -e "${CYAN}Testes concluídos em: $(date '+%Y-%m-%d %H:%M:%S')${NC}"
echo -e "${CYAN}================================================${NC}\n"

# Retornar código de saída
if [ $FAILED_TESTS -eq 0 ]; then
    exit 0
else
    exit 1
fi
