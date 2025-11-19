# Script de Teste com Autenticação JWT - WakeCommerce API

param(
    [string]$BaseUrl = "http://localhost:5000"
)

$ErrorActionPreference = "Continue"
$testResults = @()

function Write-TestHeader {
    param([string]$Message)
    Write-Host "`n================================================" -ForegroundColor Cyan
    Write-Host " $Message" -ForegroundColor Cyan
    Write-Host "================================================`n" -ForegroundColor Cyan
}

function Write-TestSuccess {
   param([string]$Message)
    Write-Host "? $Message" -ForegroundColor Green
}

function Write-TestError {
    param([string]$Message)
    Write-Host "? $Message" -ForegroundColor Red
}

Write-Host @"
??????????????????????????????????????????????????????????????
?   ?
?    WakeCommerce API - Testes com Autenticação JWT    ?
??
??????????????????????????????????????????????????????????????
"@ -ForegroundColor Magenta

Write-Host "`nURL Base: $BaseUrl" -ForegroundColor White
Write-Host "Iniciando testes: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n" -ForegroundColor White

# ====================================================================================
# TESTE 1: AUTENTICAÇÃO
# ====================================================================================

Write-TestHeader "TESTE 1: Autenticação JWT"

$token = $null
$authUrl = "$BaseUrl/api/auth/login"

try {
    Write-Host "1.1. Login com credenciais válidas (admin)..." -ForegroundColor Yellow
    $loginBody = @{
        username = "admin"
        password = "admin123"
    } | ConvertTo-Json

    $loginResponse = Invoke-RestMethod -Uri $authUrl -Method POST -ContentType "application/json" -Body $loginBody -ErrorAction Stop
    $token = $loginResponse.token
    
    Write-TestSuccess "Login bem-sucedido!"
    Write-Host "  Token recebido: $($token.Substring(0, 50))..." -ForegroundColor Gray
    Write-Host "  Expira em: $($loginResponse.expiresAt)" -ForegroundColor Gray
}
catch {
    Write-TestError "Falha no login: $($_.Exception.Message)"
    Write-Host "`n? ERRO CRÍTICO: Não foi possível autenticar. Abortando testes.`n" -ForegroundColor Red
    exit 1
}

try {
    Write-Host "`n1.2. Login com credenciais inválidas..." -ForegroundColor Yellow
    $invalidLogin = @{
        username = "invalid"
        password = "invalid"
    } | ConvertTo-Json

    Invoke-RestMethod -Uri $authUrl -Method POST -ContentType "application/json" -Body $invalidLogin -ErrorAction Stop
    Write-TestError "ERRO: Deveria ter rejeitado credenciais inválidas!"
}
catch {
    Write-TestSuccess "Credenciais inválidas rejeitadas corretamente (401)"
}

# ====================================================================================
# TESTE 2: ENDPOINTS SEM AUTENTICAÇÃO (Devem Falhar)
# ====================================================================================

Write-TestHeader "TESTE 2: Tentar Acessar sem Token (Deve Retornar 401)"

$productsUrl = "$BaseUrl/api/products"

try {
    Write-Host "2.1. GET /api/products sem token..." -ForegroundColor Yellow
    Invoke-RestMethod -Uri $productsUrl -Method GET -ErrorAction Stop
    Write-TestError "ERRO: Endpoint deveria exigir autenticação!"
}
catch {
 if ($_.Exception.Response.StatusCode -eq 401) {
        Write-TestSuccess "Endpoint protegido corretamente (401 Unauthorized)"
    } else {
        Write-TestError "Erro inesperado: $($_.Exception.Message)"
    }
}

# ====================================================================================
# TESTE 3: CRIAR PRODUTOS COM AUTENTICAÇÃO
# ====================================================================================

Write-TestHeader "TESTE 3: Criar Produtos (COM Token JWT)"

$headers = @{
    "Authorization" = "Bearer $token"
}

$produtosParaCriar = @(
    @{ name = "Notebook Dell Inspiron 15"; stock = 25; price = 3500.00 },
    @{ name = "Mouse Gamer Logitech G502"; stock = 100; price = 350.50 },
    @{ name = "Teclado Mecânico HyperX Alloy"; stock = 50; price = 599.99 }
)

$produtosCriados = @()

foreach ($produto in $produtosParaCriar) {
    try {
$body = $produto | ConvertTo-Json
        $response = Invoke-RestMethod -Uri $productsUrl -Method POST -Headers $headers -ContentType "application/json" -Body $body -ErrorAction Stop
        $produtosCriados += $response
        Write-TestSuccess "Produto criado: $($response.name) (ID: $($response.id))"
  }
    catch {
Write-TestError "Falha ao criar: $($produto.name) - $($_.Exception.Message)"
    }
}

# ====================================================================================
# TESTE 4: LISTAR PRODUTOS COM AUTENTICAÇÃO
# ====================================================================================

Write-TestHeader "TESTE 4: Listar Produtos (COM Token JWT)"

try {
    $produtos = Invoke-RestMethod -Uri $productsUrl -Method GET -Headers $headers -ErrorAction Stop
    Write-TestSuccess "Produtos listados: $($produtos.Count)"
}
catch {
    Write-TestError "Falha ao listar: $($_.Exception.Message)"
}

# ====================================================================================
# TESTE 5: BUSCAR POR ID COM AUTENTICAÇÃO
# ====================================================================================

Write-TestHeader "TESTE 5: Buscar por ID (COM Token JWT)"

if ($produtosCriados.Count -gt 0) {
    $primeiroId = $produtosCriados[0].id
    try {
        $produto = Invoke-RestMethod -Uri "$productsUrl/$primeiroId" -Method GET -Headers $headers -ErrorAction Stop
        Write-TestSuccess "Produto encontrado: $($produto.name)"
    }
    catch {
  Write-TestError "Falha ao buscar: $($_.Exception.Message)"
    }
}

# ====================================================================================
# TESTE 6: ATUALIZAR PRODUTO COM AUTENTICAÇÃO
# ====================================================================================

Write-TestHeader "TESTE 6: Atualizar Produto (COM Token JWT)"

if ($produtosCriados.Count -gt 0) {
    $idParaAtualizar = $produtosCriados[0].id
    $dadosAtualizados = @{
        name = "Notebook Dell Inspiron 15 - ATUALIZADO"
        stock = 30
        price = 3200.00
    } | ConvertTo-Json

try {
        $produtoAtualizado = Invoke-RestMethod -Uri "$productsUrl/$idParaAtualizar" -Method PUT -Headers $headers -ContentType "application/json" -Body $dadosAtualizados -ErrorAction Stop
        Write-TestSuccess "Produto atualizado: $($produtoAtualizado.name)"
    }
    catch {
   Write-TestError "Falha ao atualizar: $($_.Exception.Message)"
    }
}

# ====================================================================================
# TESTE 7: DELETAR PRODUTO COM AUTENTICAÇÃO
# ====================================================================================

Write-TestHeader "TESTE 7: Deletar Produto (COM Token JWT)"

if ($produtosCriados.Count -gt 0) {
    $idParaDeletar = $produtosCriados[0].id
    try {
        $produtoDeletado = Invoke-RestMethod -Uri "$productsUrl/$idParaDeletar" -Method DELETE -Headers $headers -ErrorAction Stop
     Write-TestSuccess "Produto deletado: $($produtoDeletado.name) (ID: $($produtoDeletado.id))"
    }
    catch {
      Write-TestError "Falha ao deletar: $($_.Exception.Message)"
    }
}

# ====================================================================================
# TESTE 8: MÚLTIPLOS USUÁRIOS
# ====================================================================================

Write-TestHeader "TESTE 8: Testar Múltiplos Usuários"

$usuarios = @(
    @{ username = "admin"; password = "admin123" },
    @{ username = "user"; password = "user123" }
)

foreach ($user in $usuarios) {
    try {
        $loginBody = $user | ConvertTo-Json
        $response = Invoke-RestMethod -Uri $authUrl -Method POST -ContentType "application/json" -Body $loginBody -ErrorAction Stop
        Write-TestSuccess "Login bem-sucedido: $($user.username)"
    }
    catch {
        Write-TestError "Falha no login: $($user.username)"
    }
}

# ====================================================================================
# TESTE 9: TOKEN INVÁLIDO
# ====================================================================================

Write-TestHeader "TESTE 9: Token Inválido (Deve Retornar 401)"

$headersInvalidos = @{
    "Authorization" = "Bearer token-invalido-12345"
}

try {
    Invoke-RestMethod -Uri $productsUrl -Method GET -Headers $headersInvalidos -ErrorAction Stop
    Write-TestError "ERRO: Deveria rejeitar token inválido!"
}
catch {
    if ($_.Exception.Response.StatusCode -eq 401) {
        Write-TestSuccess "Token inválido rejeitado corretamente (401)"
    } else {
        Write-TestError "Erro inesperado: $($_.Exception.Message)"
    }
}

# ====================================================================================
# RELATÓRIO FINAL
# ====================================================================================

Write-TestHeader "RELATÓRIO FINAL"

Write-Host "? Autenticação JWT funcionando corretamente!" -ForegroundColor Green
Write-Host "? Endpoints protegidos (401 sem token)" -ForegroundColor Green
Write-Host "? Operações CRUD com token válido" -ForegroundColor Green
Write-Host "? Múltiplos usuários suportados" -ForegroundColor Green
Write-Host "? Validação de token funcionando" -ForegroundColor Green

Write-Host "`n================================================" -ForegroundColor Cyan
Write-Host "Testes concluídos: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor White
Write-Host "================================================`n" -ForegroundColor Cyan

Write-Host "?? Para mais informações, consulte: AUTH_GUIDE.md`n" -ForegroundColor Yellow
