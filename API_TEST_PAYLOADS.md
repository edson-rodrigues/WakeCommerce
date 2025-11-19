# ?? Payloads de Teste - WakeCommerce API

Este arquivo contém exemplos de payloads para testar todos os endpoints da API.

## ?? URL Base
```
http://localhost:5000
```

---

## ?? 1. GET /api/products - Listar Todos os Produtos

### Teste 1.1: Listar todos (sem filtros)

**cURL (Windows CMD)**
```bash
curl -X GET "http://localhost:5000/api/products"
```

**cURL (PowerShell)**
```powershell
curl.exe -X GET "http://localhost:5000/api/products"
```

**PowerShell (Invoke-RestMethod)**
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products" -Method GET
```

---

### Teste 1.2: Listar com busca por nome

**cURL**
```bash
curl -X GET "http://localhost:5000/api/products?searchTerm=Notebook"
```

**PowerShell**
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products?searchTerm=Notebook" -Method GET
```

---

### Teste 1.3: Listar ordenado por nome (crescente)

**cURL**
```bash
curl -X GET "http://localhost:5000/api/products?orderBy=name"
```

**PowerShell**
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products?orderBy=name" -Method GET
```

---

### Teste 1.4: Listar ordenado por nome (decrescente)

**cURL**
```bash
curl -X GET "http://localhost:5000/api/products?orderBy=name_desc"
```

**PowerShell**
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products?orderBy=name_desc" -Method GET
```

---

### Teste 1.5: Listar ordenado por preço (crescente)

**cURL**
```bash
curl -X GET "http://localhost:5000/api/products?orderBy=price"
```

**PowerShell**
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products?orderBy=price" -Method GET
```

---

### Teste 1.6: Listar ordenado por preço (decrescente)

**cURL**
```bash
curl -X GET "http://localhost:5000/api/products?orderBy=price_desc"
```

**PowerShell**
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products?orderBy=price_desc" -Method GET
```

---

### Teste 1.7: Listar ordenado por estoque

**cURL**
```bash
curl -X GET "http://localhost:5000/api/products?orderBy=stock"
```

**PowerShell**
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products?orderBy=stock" -Method GET
```

---

### Teste 1.8: Listar ordenado por data de criação

**cURL**
```bash
curl -X GET "http://localhost:5000/api/products?orderBy=createdat"
```

**PowerShell**
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products?orderBy=createdat" -Method GET
```

---

### Teste 1.9: Busca com ordenação combinada

**cURL**
```bash
curl -X GET "http://localhost:5000/api/products?searchTerm=Mouse&orderBy=price_desc"
```

**PowerShell**
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products?searchTerm=Mouse&orderBy=price_desc" -Method GET
```

---

## ?? 2. GET /api/products/{id} - Obter Produto por ID

### Teste 2.1: Buscar produto existente (ID 1)

**cURL**
```bash
curl -X GET "http://localhost:5000/api/products/1"
```

**PowerShell**
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products/1" -Method GET
```

---

### Teste 2.2: Buscar produto inexistente (deve retornar 404)

**cURL**
```bash
curl -X GET "http://localhost:5000/api/products/9999"
```

**PowerShell**
```powershell
try {
    Invoke-RestMethod -Uri "http://localhost:5000/api/products/9999" -Method GET
} catch {
    Write-Host "Erro esperado: $($_.Exception.Message)"
}
```

---

## ? 3. POST /api/products - Criar Novo Produto

### Teste 3.1: Criar Notebook

**JSON Payload**
```json
{
  "name": "Notebook Dell Inspiron 15",
  "stock": 25,
  "price": 3500.00
}
```

**cURL**
```bash
curl -X POST "http://localhost:5000/api/products" ^
  -H "Content-Type: application/json" ^
  -d "{\"name\":\"Notebook Dell Inspiron 15\",\"stock\":25,\"price\":3500.00}"
```

**PowerShell**
```powershell
$body = @{
    name = "Notebook Dell Inspiron 15"
    stock = 25
    price = 3500.00
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
    -Method POST `
    -ContentType "application/json" `
    -Body $body
```

---

### Teste 3.2: Criar Mouse Gamer

**JSON Payload**
```json
{
  "name": "Mouse Gamer Logitech G502",
  "stock": 100,
  "price": 350.50
}
```

**cURL**
```bash
curl -X POST "http://localhost:5000/api/products" ^
  -H "Content-Type: application/json" ^
  -d "{\"name\":\"Mouse Gamer Logitech G502\",\"stock\":100,\"price\":350.50}"
```

**PowerShell**
```powershell
$body = @{
    name = "Mouse Gamer Logitech G502"
    stock = 100
    price = 350.50
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
    -Method POST `
    -ContentType "application/json" `
    -Body $body
```

---

### Teste 3.3: Criar Teclado Mecânico

**JSON Payload**
```json
{
  "name": "Teclado Mecânico HyperX Alloy",
  "stock": 50,
  "price": 599.99
}
```

**PowerShell**
```powershell
$body = @{
    name = "Teclado Mecânico HyperX Alloy"
    stock = 50
    price = 599.99
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
    -Method POST `
    -ContentType "application/json" `
    -Body $body
```

---

### Teste 3.4: Criar Monitor

**JSON Payload**
```json
{
  "name": "Monitor LG 27 4K UltraHD",
  "stock": 15,
  "price": 1899.00
}
```

**PowerShell**
```powershell
$body = @{
    name = "Monitor LG 27 4K UltraHD"
    stock = 15
    price = 1899.00
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
    -Method POST `
 -ContentType "application/json" `
    -Body $body
```

---

### Teste 3.5: Criar Webcam

**JSON Payload**
```json
{
  "name": "Webcam Logitech C920 Full HD",
  "stock": 75,
  "price": 450.00
}
```

**PowerShell**
```powershell
$body = @{
 name = "Webcam Logitech C920 Full HD"
    stock = 75
    price = 450.00
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
    -Method POST `
    -ContentType "application/json" `
    -Body $body
```

---

### Teste 3.6: Criar produto com estoque zero (deve funcionar)

**JSON Payload**
```json
{
  "name": "Produto em Pré-venda",
  "stock": 0,
  "price": 100.00
}
```

**PowerShell**
```powershell
$body = @{
    name = "Produto em Pré-venda"
    stock = 0
    price = 100.00
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
    -Method POST `
    -ContentType "application/json" `
    -Body $body
```

---

### ? Teste 3.7: Criar produto com nome vazio (deve falhar - 400)

**JSON Payload**
```json
{
  "name": "",
  "stock": 10,
  "price": 100.00
}
```

**PowerShell**
```powershell
$body = @{
    name = ""
    stock = 10
    price = 100.00
} | ConvertTo-Json

try {
    Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
      -Method POST `
        -ContentType "application/json" `
   -Body $body
} catch {
    Write-Host "Erro esperado: $($_.Exception.Message)" -ForegroundColor Yellow
}
```

---

### ? Teste 3.8: Criar produto com preço negativo (deve falhar - 400)

**JSON Payload**
```json
{
  "name": "Produto Inválido",
  "stock": 10,
  "price": -50.00
}
```

**PowerShell**
```powershell
$body = @{
    name = "Produto Inválido"
    stock = 10
    price = -50.00
} | ConvertTo-Json

try {
    Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
        -Method POST `
 -ContentType "application/json" `
        -Body $body
} catch {
    Write-Host "Erro esperado: $($_.Exception.Message)" -ForegroundColor Yellow
}
```

---

### ? Teste 3.9: Criar produto com estoque negativo (deve falhar - 400)

**JSON Payload**
```json
{
  "name": "Produto Inválido",
  "stock": -5,
  "price": 100.00
}
```

**PowerShell**
```powershell
$body = @{
    name = "Produto Inválido"
    stock = -5
    price = 100.00
} | ConvertTo-Json

try {
    Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
        -Method POST `
      -ContentType "application/json" `
-Body $body
} catch {
    Write-Host "Erro esperado: $($_.Exception.Message)" -ForegroundColor Yellow
}
```

---

## ?? 4. PUT /api/products/{id} - Atualizar Produto

### Teste 4.1: Atualizar produto existente (ID 1)

**JSON Payload**
```json
{
  "name": "Notebook Dell Inspiron 15 - ATUALIZADO",
  "stock": 30,
  "price": 3200.00
}
```

**cURL**
```bash
curl -X PUT "http://localhost:5000/api/products/1" ^
  -H "Content-Type: application/json" ^
  -d "{\"name\":\"Notebook Dell Inspiron 15 - ATUALIZADO\",\"stock\":30,\"price\":3200.00}"
```

**PowerShell**
```powershell
$body = @{
    name = "Notebook Dell Inspiron 15 - ATUALIZADO"
    stock = 30
    price = 3200.00
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/api/products/1" `
    -Method PUT `
    -ContentType "application/json" `
    -Body $body
```

---

### Teste 4.2: Atualizar apenas o preço

**JSON Payload**
```json
{
  "name": "Mouse Gamer Logitech G502",
  "stock": 100,
  "price": 299.99
}
```

**PowerShell**
```powershell
$body = @{
    name = "Mouse Gamer Logitech G502"
    stock = 100
    price = 299.99
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/api/products/2" `
    -Method PUT `
 -ContentType "application/json" `
    -Body $body
```

---

### Teste 4.3: Atualizar apenas o estoque

**JSON Payload**
```json
{
  "name": "Teclado Mecânico HyperX Alloy",
  "stock": 75,
  "price": 599.99
}
```

**PowerShell**
```powershell
$body = @{
    name = "Teclado Mecânico HyperX Alloy"
    stock = 75
    price = 599.99
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/api/products/3" `
    -Method PUT `
    -ContentType "application/json" `
    -Body $body
```

---

### ? Teste 4.4: Atualizar produto inexistente (deve retornar 404)

**JSON Payload**
```json
{
  "name": "Produto Fantasma",
  "stock": 10,
  "price": 100.00
}
```

**PowerShell**
```powershell
$body = @{
    name = "Produto Fantasma"
    stock = 10
    price = 100.00
} | ConvertTo-Json

try {
    Invoke-RestMethod -Uri "http://localhost:5000/api/products/9999" `
        -Method PUT `
     -ContentType "application/json" `
   -Body $body
} catch {
    Write-Host "Erro esperado: $($_.Exception.Message)" -ForegroundColor Yellow
}
```

---

### ? Teste 4.5: Atualizar com preço negativo (deve falhar - 400)

**JSON Payload**
```json
{
  "name": "Produto Válido",
  "stock": 10,
  "price": -100.00
}
```

**PowerShell**
```powershell
$body = @{
    name = "Produto Válido"
    stock = 10
    price = -100.00
} | ConvertTo-Json

try {
    Invoke-RestMethod -Uri "http://localhost:5000/api/products/1" `
    -Method PUT `
 -ContentType "application/json" `
     -Body $body
} catch {
    Write-Host "Erro esperado: $($_.Exception.Message)" -ForegroundColor Yellow
}
```

---

## ??? 5. DELETE /api/products/{id} - Deletar Produto

### Teste 5.1: Deletar produto existente (ID 1)

**cURL**
```bash
curl -X DELETE "http://localhost:5000/api/products/1"
```

**PowerShell**
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products/1" -Method DELETE
```

---

### Teste 5.2: Deletar outro produto (ID 2)

**PowerShell**
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products/2" -Method DELETE
```

---

### ? Teste 5.3: Deletar produto inexistente (deve retornar 404)

**PowerShell**
```powershell
try {
    Invoke-RestMethod -Uri "http://localhost:5000/api/products/9999" -Method DELETE
} catch {
    Write-Host "Erro esperado: Produto não encontrado" -ForegroundColor Yellow
}
```

---

## ?? Script Completo de Teste (PowerShell)

Execute todos os testes em sequência:

```powershell
$baseUrl = "http://localhost:5000/api/products"

Write-Host "=== Teste 1: Criar Produtos ===" -ForegroundColor Cyan

$produtos = @(
    @{ name = "Notebook Dell"; stock = 25; price = 3500.00 },
    @{ name = "Mouse Gamer"; stock = 100; price = 350.50 },
 @{ name = "Teclado Mecânico"; stock = 50; price = 599.99 },
    @{ name = "Monitor 4K"; stock = 15; price = 1899.00 },
    @{ name = "Webcam HD"; stock = 75; price = 450.00 }
)

$ids = @()
foreach ($produto in $produtos) {
    $body = $produto | ConvertTo-Json
    $result = Invoke-RestMethod -Uri $baseUrl -Method POST -ContentType "application/json" -Body $body
    $ids += $result.id
    Write-Host "Criado: $($result.name) - ID: $($result.id)" -ForegroundColor Green
}

Write-Host "`n=== Teste 2: Listar Todos ===" -ForegroundColor Cyan
$todos = Invoke-RestMethod -Uri $baseUrl -Method GET
Write-Host "Total de produtos: $($todos.Count)" -ForegroundColor Green

Write-Host "`n=== Teste 3: Buscar por ID ===" -ForegroundColor Cyan
$produto = Invoke-RestMethod -Uri "$baseUrl/$($ids[0])" -Method GET
Write-Host "Produto encontrado: $($produto.name)" -ForegroundColor Green

Write-Host "`n=== Teste 4: Buscar com filtro ===" -ForegroundColor Cyan
$filtrado = Invoke-RestMethod -Uri "$baseUrl?searchTerm=Mouse" -Method GET
Write-Host "Produtos encontrados: $($filtrado.Count)" -ForegroundColor Green

Write-Host "`n=== Teste 5: Ordenar por preço ===" -ForegroundColor Cyan
$ordenado = Invoke-RestMethod -Uri "$baseUrl?orderBy=price_desc" -Method GET
Write-Host "Produto mais caro: $($ordenado[0].name) - R$ $($ordenado[0].price)" -ForegroundColor Green

Write-Host "`n=== Teste 6: Atualizar Produto ===" -ForegroundColor Cyan
$updateBody = @{
    name = "Notebook Dell ATUALIZADO"
    stock = 30
    price = 3200.00
} | ConvertTo-Json

$atualizado = Invoke-RestMethod -Uri "$baseUrl/$($ids[0])" -Method PUT -ContentType "application/json" -Body $updateBody
Write-Host "Produto atualizado: $($atualizado.name)" -ForegroundColor Green

Write-Host "`n=== Teste 7: Deletar Produto ===" -ForegroundColor Cyan
Invoke-RestMethod -Uri "$baseUrl/$($ids[0])" -Method DELETE
Write-Host "Produto deletado com sucesso" -ForegroundColor Green

Write-Host "`n=== Teste 8: Verificar Deleção ===" -ForegroundColor Cyan
try {
    Invoke-RestMethod -Uri "$baseUrl/$($ids[0])" -Method GET
} catch {
    Write-Host "Produto não encontrado (esperado)" -ForegroundColor Yellow
}

Write-Host "`n=== Todos os testes concluídos! ===" -ForegroundColor Cyan
```

---

## ?? Validações Esperadas

### ? Casos de Sucesso
- **GET /api/products**: Retorna 200 OK com lista de produtos
- **GET /api/products/{id}**: Retorna 200 OK com o produto
- **POST /api/products**: Retorna 201 Created com o produto criado
- **PUT /api/products/{id}**: Retorna 200 OK com o produto atualizado
- **DELETE /api/products/{id}**: Retorna 204 No Content

### ? Casos de Erro
- **GET /api/products/{id}** (inexistente): Retorna 404 Not Found
- **POST /api/products** (dados inválidos): Retorna 400 Bad Request
- **PUT /api/products/{id}** (inexistente): Retorna 404 Not Found
- **PUT /api/products/{id}** (dados inválidos): Retorna 400 Bad Request
- **DELETE /api/products/{id}** (inexistente): Retorna 404 Not Found

---

## ?? Campos de Ordenação Válidos

- `name` - Ordena por nome (A-Z)
- `name_desc` - Ordena por nome (Z-A)
- `stock` - Ordena por estoque (menor para maior)
- `stock_desc` - Ordena por estoque (maior para menor)
- `price` - Ordena por preço (menor para maior)
- `price_desc` - Ordena por preço (maior para menor)
- `createdat` - Ordena por data de criação (mais antigo primeiro)
- `createdat_desc` - Ordena por data de criação (mais recente primeiro)

---

## ?? Dicas

1. **Swagger UI**: Acesse `http://localhost:5000/swagger` para testar interativamente
2. **Postman**: Importe os cURLs acima diretamente no Postman
3. **Insomnia**: Crie requests usando os JSONs de exemplo
4. **PowerShell**: Mais fácil para automação de testes no Windows

---

## ?? Troubleshooting

Se encontrar erros:

1. Verifique se a API está rodando: `http://localhost:5000/swagger`
2. Verifique os logs da aplicação
3. Certifique-se de usar `Content-Type: application/json`
4. Para PowerShell, use `-ContentType` e `-Body` corretamente
5. IDs devem existir para operações UPDATE e DELETE
