# Script de Teste Automatizado - WakeCommerce API
# Execute este script para testar todos os endpoints da API

param(
    [string]$BaseUrl = "http://localhost:5000"
)

$ErrorActionPreference = "Continue"
$apiUrl = "$BaseUrl/api/products"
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

function Write-TestWarning {
    param([string]$Message)
    Write-Host "? $Message" -ForegroundColor Yellow
}

function Add-TestResult {
    param(
        [string]$TestName,
        [bool]$Success,
        [string]$Message
    )
    $script:testResults += [PSCustomObject]@{
      Test = $TestName
        Success = $Success
        Message = $Message
    }
}

Write-Host @"
??????????????????????????????????????????????????????????????
?        ?
?        WakeCommerce API - Suite de Testes Automatizada?
?     ?
??????????????????????????????????????????????????????????????
"@ -ForegroundColor Magenta

Write-Host "`nURL Base: $BaseUrl" -ForegroundColor White
Write-Host "Iniciando testes em: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n" -ForegroundColor White

# ====================================================================================
# TESTE 1: CRIAR PRODUTOS
# ====================================================================================

Write-TestHeader "TESTE 1: Criar Produtos"

$produtosParaCriar = @(
    @{ name = "Notebook Dell Inspiron 15"; stock = 25; price = 3500.00 },
    @{ name = "Mouse Gamer Logitech G502"; stock = 100; price = 350.50 },
    @{ name = "Teclado Mecânico HyperX Alloy"; stock = 50; price = 599.99 },
    @{ name = "Monitor LG 27 4K UltraHD"; stock = 15; price = 1899.00 },
    @{ name = "Webcam Logitech C920 Full HD"; stock = 75; price = 450.00 }
)

$produtosCriados = @()

foreach ($produto in $produtosParaCriar) {
  try {
        $body = $produto | ConvertTo-Json
        $response = Invoke-RestMethod -Uri $apiUrl -Method POST -ContentType "application/json" -Body $body -ErrorAction Stop
      $produtosCriados += $response
        Write-TestSuccess "Produto criado: $($response.name) (ID: $($response.id))"
        Add-TestResult -TestName "Criar: $($produto.name)" -Success $true -Message "ID: $($response.id)"
    }
    catch {
        Write-TestError "Falha ao criar: $($produto.name) - Erro: $($_.Exception.Message)"
        Add-TestResult -TestName "Criar: $($produto.name)" -Success $false -Message $_.Exception.Message
    }
}

Write-Host "`nTotal de produtos criados: $($produtosCriados.Count)" -ForegroundColor White

# ====================================================================================
# TESTE 2: LISTAR TODOS OS PRODUTOS
# ====================================================================================

Write-TestHeader "TESTE 2: Listar Todos os Produtos"

try {
    $todosOsProdutos = Invoke-RestMethod -Uri $apiUrl -Method GET -ErrorAction Stop
  Write-TestSuccess "Total de produtos listados: $($todosOsProdutos.Count)"
    Add-TestResult -TestName "Listar todos" -Success $true -Message "Encontrados: $($todosOsProdutos.Count)"
    
    Write-Host "`nProdutos encontrados:" -ForegroundColor Yellow
    $todosOsProdutos | ForEach-Object {
   Write-Host "  - ID: $($_.id) | $($_.name) | Estoque: $($_.stock) | Preço: R$ $($_.price)" -ForegroundColor Gray
    }
}
catch {
    Write-TestError "Falha ao listar produtos - Erro: $($_.Exception.Message)"
    Add-TestResult -TestName "Listar todos" -Success $false -Message $_.Exception.Message
}

# ====================================================================================
# TESTE 3: BUSCAR POR ID
# ====================================================================================

Write-TestHeader "TESTE 3: Buscar Produto por ID"

if ($produtosCriados.Count -gt 0) {
    $primeiroId = $produtosCriados[0].id
    try {
        $produto = Invoke-RestMethod -Uri "$apiUrl/$primeiroId" -Method GET -ErrorAction Stop
        Write-TestSuccess "Produto encontrado: $($produto.name)"
        Add-TestResult -TestName "Buscar por ID existente" -Success $true -Message "ID: $primeiroId"
    }
 catch {
        Write-TestError "Falha ao buscar produto ID $primeiroId - Erro: $($_.Exception.Message)"
        Add-TestResult -TestName "Buscar por ID existente" -Success $false -Message $_.Exception.Message
    }
}

# ====================================================================================
# TESTE 4: BUSCAR COM FILTRO DE NOME
# ====================================================================================

Write-TestHeader "TESTE 4: Buscar com Filtro de Nome"

try {
    $produtosFiltrados = Invoke-RestMethod -Uri "$apiUrl?searchTerm=Mouse" -Method GET -ErrorAction Stop
    Write-TestSuccess "Produtos encontrados com 'Mouse': $($produtosFiltrados.Count)"
    Add-TestResult -TestName "Buscar com filtro" -Success $true -Message "Encontrados: $($produtosFiltrados.Count)"
    
    $produtosFiltrados | ForEach-Object {
        Write-Host "  - $($_.name)" -ForegroundColor Gray
    }
}
catch {
    Write-TestError "Falha ao buscar com filtro - Erro: $($_.Exception.Message)"
    Add-TestResult -TestName "Buscar com filtro" -Success $false -Message $_.Exception.Message
}

# ====================================================================================
# TESTE 5: ORDENAÇÃO
# ====================================================================================

Write-TestHeader "TESTE 5: Testes de Ordenação"

$ordenacoes = @(
    @{ orderBy = "name"; desc = "Nome (A-Z)" },
    @{ orderBy = "name_desc"; desc = "Nome (Z-A)" },
    @{ orderBy = "price"; desc = "Preço (Crescente)" },
    @{ orderBy = "price_desc"; desc = "Preço (Decrescente)" },
    @{ orderBy = "stock"; desc = "Estoque (Crescente)" },
  @{ orderBy = "stock_desc"; desc = "Estoque (Decrescente)" }
)

foreach ($ord in $ordenacoes) {
    try {
        $resultado = Invoke-RestMethod -Uri "$apiUrl?orderBy=$($ord.orderBy)" -Method GET -ErrorAction Stop
        Write-TestSuccess "Ordenação por $($ord.desc): $($resultado.Count) produtos"
        Add-TestResult -TestName "Ordenar por $($ord.desc)" -Success $true -Message "OK"
    }
    catch {
        Write-TestError "Falha na ordenação por $($ord.desc) - Erro: $($_.Exception.Message)"
        Add-TestResult -TestName "Ordenar por $($ord.desc)" -Success $false -Message $_.Exception.Message
    }
}

# ====================================================================================
# TESTE 6: ATUALIZAR PRODUTO
# ====================================================================================

Write-TestHeader "TESTE 6: Atualizar Produto"

if ($produtosCriados.Count -gt 0) {
    $idParaAtualizar = $produtosCriados[0].id
    $dadosAtualizados = @{
        name = "Notebook Dell Inspiron 15 - ATUALIZADO"
        stock = 30
        price = 3200.00
    } | ConvertTo-Json

    try {
        $produtoAtualizado = Invoke-RestMethod -Uri "$apiUrl/$idParaAtualizar" -Method PUT -ContentType "application/json" -Body $dadosAtualizados -ErrorAction Stop
        Write-TestSuccess "Produto atualizado: $($produtoAtualizado.name)"
        Write-Host "  Novo estoque: $($produtoAtualizado.stock)" -ForegroundColor Gray
        Write-Host "  Novo preço: R$ $($produtoAtualizado.price)" -ForegroundColor Gray
        Add-TestResult -TestName "Atualizar produto" -Success $true -Message "ID: $idParaAtualizar"
  }
    catch {
        Write-TestError "Falha ao atualizar produto - Erro: $($_.Exception.Message)"
        Add-TestResult -TestName "Atualizar produto" -Success $false -Message $_.Exception.Message
    }
}

# ====================================================================================
# TESTE 7: VALIDAÇÕES DE ERRO
# ====================================================================================

Write-TestHeader "TESTE 7: Validações de Erro (Casos Negativos)"

# Teste 7.1: Nome vazio
Write-Host "7.1. Criar produto com nome vazio..." -ForegroundColor Yellow
try {
    $bodyInvalido = @{ name = ""; stock = 10; price = 100.00 } | ConvertTo-Json
    Invoke-RestMethod -Uri $apiUrl -Method POST -ContentType "application/json" -Body $bodyInvalido -ErrorAction Stop
 Write-TestError "ERRO: Deveria ter falhado com nome vazio!"
    Add-TestResult -TestName "Validar nome vazio" -Success $false -Message "Aceitou nome vazio"
}
catch {
    Write-TestSuccess "Validação OK: Nome vazio foi rejeitado"
    Add-TestResult -TestName "Validar nome vazio" -Success $true -Message "Rejeitado corretamente"
}

# Teste 7.2: Preço negativo
Write-Host "7.2. Criar produto com preço negativo..." -ForegroundColor Yellow
try {
    $bodyInvalido = @{ name = "Produto Teste"; stock = 10; price = -50.00 } | ConvertTo-Json
    Invoke-RestMethod -Uri $apiUrl -Method POST -ContentType "application/json" -Body $bodyInvalido -ErrorAction Stop
    Write-TestError "ERRO: Deveria ter falhado com preço negativo!"
    Add-TestResult -TestName "Validar preço negativo" -Success $false -Message "Aceitou preço negativo"
}
catch {
    Write-TestSuccess "Validação OK: Preço negativo foi rejeitado"
    Add-TestResult -TestName "Validar preço negativo" -Success $true -Message "Rejeitado corretamente"
}

# Teste 7.3: Estoque negativo
Write-Host "7.3. Criar produto com estoque negativo..." -ForegroundColor Yellow
try {
    $bodyInvalido = @{ name = "Produto Teste"; stock = -5; price = 100.00 } | ConvertTo-Json
    Invoke-RestMethod -Uri $apiUrl -Method POST -ContentType "application/json" -Body $bodyInvalido -ErrorAction Stop
    Write-TestError "ERRO: Deveria ter falhado com estoque negativo!"
    Add-TestResult -TestName "Validar estoque negativo" -Success $false -Message "Aceitou estoque negativo"
}
catch {
    Write-TestSuccess "Validação OK: Estoque negativo foi rejeitado"
    Add-TestResult -TestName "Validar estoque negativo" -Success $true -Message "Rejeitado corretamente"
}

# Teste 7.4: Buscar ID inexistente
Write-Host "7.4. Buscar produto com ID inexistente..." -ForegroundColor Yellow
try {
    Invoke-RestMethod -Uri "$apiUrl/99999" -Method GET -ErrorAction Stop
    Write-TestError "ERRO: Deveria ter retornado 404 para ID inexistente!"
    Add-TestResult -TestName "Validar ID inexistente" -Success $false -Message "Retornou produto inexistente"
}
catch {
    Write-TestSuccess "Validação OK: ID inexistente retornou 404"
    Add-TestResult -TestName "Validar ID inexistente" -Success $true -Message "404 retornado corretamente"
}

# ====================================================================================
# TESTE 8: DELETAR PRODUTOS
# ====================================================================================

Write-TestHeader "TESTE 8: Deletar Produtos"

if ($produtosCriados.Count -gt 0) {
    $idParaDeletar = $produtosCriados[0].id
    try {
        Invoke-RestMethod -Uri "$apiUrl/$idParaDeletar" -Method DELETE -ErrorAction Stop
        Write-TestSuccess "Produto deletado: ID $idParaDeletar"
     Add-TestResult -TestName "Deletar produto" -Success $true -Message "ID: $idParaDeletar"
   
        # Verificar se foi realmente deletado
        try {
  Invoke-RestMethod -Uri "$apiUrl/$idParaDeletar" -Method GET -ErrorAction Stop
    Write-TestWarning "AVISO: Produto ainda pode ser encontrado após deleção!"
        }
        catch {
            Write-TestSuccess "Confirmado: Produto não existe mais (404)"
        }
    }
    catch {
        Write-TestError "Falha ao deletar produto - Erro: $($_.Exception.Message)"
        Add-TestResult -TestName "Deletar produto" -Success $false -Message $_.Exception.Message
    }
}

# ====================================================================================
# RELATÓRIO FINAL
# ====================================================================================

Write-TestHeader "RELATÓRIO FINAL"

$totalTestes = $testResults.Count
$testesPassaram = ($testResults | Where-Object { $_.Success -eq $true }).Count
$testesFalharam = ($testResults | Where-Object { $_.Success -eq $false }).Count
$percentualSucesso = [math]::Round(($testesPassaram / $totalTestes) * 100, 2)

Write-Host "Total de Testes: $totalTestes" -ForegroundColor White
Write-Host "Testes Passaram: $testesPassaram" -ForegroundColor Green
Write-Host "Testes Falharam: $testesFalharam" -ForegroundColor Red
Write-Host "Taxa de Sucesso: $percentualSucesso%" -ForegroundColor $(if ($percentualSucesso -ge 90) { "Green" } elseif ($percentualSucesso -ge 70) { "Yellow" } else { "Red" })

if ($testesFalharam -gt 0) {
    Write-Host "`nTestes que Falharam:" -ForegroundColor Red
    $testResults | Where-Object { $_.Success -eq $false } | ForEach-Object {
Write-Host "  ? $($_.Test): $($_.Message)" -ForegroundColor Red
    }
}

Write-Host "`n================================================" -ForegroundColor Cyan
Write-Host "Testes concluídos em: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor White
Write-Host "================================================`n" -ForegroundColor Cyan

# Exportar relatório para arquivo
$reportPath = "test-report-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
$testResults | ConvertTo-Json -Depth 3 | Out-File $reportPath
Write-Host "Relatório exportado para: $reportPath" -ForegroundColor Cyan

# Retornar código de saída baseado nos resultados
if ($testesFalharam -eq 0) {
    exit 0
} else {
    exit 1
}
