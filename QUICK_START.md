# Quick Start - Testes Rápidos da API

## ?? Início Rápido

### 1. Execute a API
```powershell
dotnet run --project WakeCommerce.API
```

### 2. Abra outro terminal e execute os testes

---

## ? Comandos Rápidos (PowerShell)

### Criar 5 produtos de uma vez
```powershell
@(
    @{ name = "Notebook Dell"; stock = 25; price = 3500.00 },
    @{ name = "Mouse Gamer"; stock = 100; price = 350.50 },
    @{ name = "Teclado Mecânico"; stock = 50; price = 599.99 },
    @{ name = "Monitor 4K"; stock = 15; price = 1899.00 },
    @{ name = "Webcam HD"; stock = 75; price = 450.00 }
) | ForEach-Object {
    $body = $_ | ConvertTo-Json
    Invoke-RestMethod -Uri "http://localhost:5000/api/products" -Method POST -ContentType "application/json" -Body $body
    Write-Host "? Criado: $($_.name)" -ForegroundColor Green
}
```

### Listar todos
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products" | Format-Table id, name, stock, price
```

### Buscar o mais caro
```powershell
(Invoke-RestMethod -Uri "http://localhost:5000/api/products?orderBy=price_desc")[0]
```

### Buscar "Mouse"
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products?searchTerm=Mouse"
```

### Atualizar produto ID 1
```powershell
$body = @{ name = "Produto Atualizado"; stock = 99; price = 1999.99 } | ConvertTo-Json
Invoke-RestMethod -Uri "http://localhost:5000/api/products/1" -Method PUT -ContentType "application/json" -Body $body
```

### Deletar produto ID 1
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products/1" -Method DELETE
```

---

## ?? Exemplos JSON Diretos

### Criar Produto
```json
POST http://localhost:5000/api/products
Content-Type: application/json

{
"name": "Produto Exemplo",
  "stock": 10,
  "price": 99.99
}
```

### Atualizar Produto
```json
PUT http://localhost:5000/api/products/1
Content-Type: application/json

{
  "name": "Produto Atualizado",
  "stock": 20,
  "price": 149.99
}
```

---

## ?? Executar Suite Completa de Testes

```powershell
.\test-api.ps1
```

Ou com URL customizada:
```powershell
.\test-api.ps1 -BaseUrl "http://localhost:5000"
```

---

## ?? Ver Relatório de Testes

Após executar `test-api.ps1`, será gerado um arquivo JSON com o relatório:

```powershell
Get-Content (Get-ChildItem -Filter "test-report-*.json" | Sort-Object LastWriteTime -Descending | Select-Object -First 1).Name | ConvertFrom-Json | Format-Table
```

---

## ?? Swagger UI

Acesse visualmente:
```
http://localhost:5000/swagger
```

---

## ?? Dicas

1. **Variável para URL**: 
```powershell
$api = "http://localhost:5000/api/products"
Invoke-RestMethod -Uri $api
```

2. **Salvar resposta**:
```powershell
$produto = Invoke-RestMethod -Uri "$api/1"
$produto.name
```

3. **Loop de criação**:
```powershell
1..10 | ForEach-Object {
    $body = @{ name = "Produto $_"; stock = $_; price = $_ * 10 } | ConvertTo-Json
    Invoke-RestMethod -Uri $api -Method POST -ContentType "application/json" -Body $body
}
```

4. **Contar produtos**:
```powershell
(Invoke-RestMethod -Uri $api).Count
```

5. **Deletar todos** (cuidado!):
```powershell
Invoke-RestMethod -Uri $api | ForEach-Object {
    Invoke-RestMethod -Uri "$api/$($_.id)" -Method DELETE
    Write-Host "Deletado: $($_.name)"
}
```

---

## ?? Cenários de Teste Comuns

### Cenário 1: CRUD Completo
```powershell
# Criar
$novo = Invoke-RestMethod -Uri $api -Method POST -ContentType "application/json" -Body '{"name":"Teste","stock":10,"price":100}'

# Ler
$produto = Invoke-RestMethod -Uri "$api/$($novo.id)"

# Atualizar
$atualizado = Invoke-RestMethod -Uri "$api/$($novo.id)" -Method PUT -ContentType "application/json" -Body '{"name":"Teste Atualizado","stock":20,"price":200}'

# Deletar
Invoke-RestMethod -Uri "$api/$($novo.id)" -Method DELETE
```

### Cenário 2: Validar Ordenação
```powershell
$porNome = Invoke-RestMethod -Uri "$api?orderBy=name"
$porPreco = Invoke-RestMethod -Uri "$api?orderBy=price_desc"

Write-Host "Mais barato: $($porPreco[-1].name) - R$ $($porPreco[-1].price)"
Write-Host "Mais caro: $($porPreco[0].name) - R$ $($porPreco[0].price)"
```

### Cenário 3: Busca e Filtro
```powershell
$todos = Invoke-RestMethod -Uri $api
$filtrados = Invoke-RestMethod -Uri "$api?searchTerm=Note"

Write-Host "Total: $($todos.Count)"
Write-Host "Com 'Note': $($filtrados.Count)"
```
