# ?? Guia Completo de Testes - WakeCommerce API

## ?? Arquivos Criados

Foram criados os seguintes arquivos para facilitar os testes da API:

### 1. **API_TEST_PAYLOADS.md** (16 KB)
Guia completo com todos os payloads de teste para cada endpoint:
- ? Exemplos usando cURL (Windows/Linux)
- ? Exemplos usando PowerShell
- ? Payloads JSON prontos para uso
- ? Testes de validação (casos de erro)
- ? Script completo de teste em PowerShell

### 2. **test-api.ps1** (14 KB)
Script automatizado de testes para Windows:
- ?? Executa todos os testes automaticamente
- ?? Gera relatório em JSON
- ? Valida casos de sucesso e erro
- ?? Interface colorida no terminal
- ?? Calcula taxa de sucesso

**Como usar:**
```powershell
.\test-api.ps1
```

### 3. **test-api.sh** (12 KB)
Script automatizado de testes para Linux/Mac:
- ?? Mesma funcionalidade do script PowerShell
- ?? Compatível com Linux/Mac
- ? Usa cURL nativo

**Como usar:**
```bash
chmod +x test-api.sh
./test-api.sh
```

### 4. **WakeCommerce.postman_collection.json** (8 KB)
Coleção completa para Postman/Insomnia:
- ?? 15+ requests pré-configurados
- ?? Variáveis de ambiente
- ? Testes de sucesso e erro
- ?? Scripts de validação automática

**Como usar:**
1. Abra o Postman
2. File ? Import
3. Selecione `WakeCommerce.postman_collection.json`
4. Pronto para usar!

### 5. **QUICK_START.md** (4.5 KB)
Guia rápido com comandos essenciais:
- ? Comandos PowerShell de uma linha
- ?? Cenários comuns de teste
- ?? Dicas e truques
- ?? Exemplos práticos

---

## ?? Como Testar a API

### Opção 1: Swagger UI (Mais Fácil) ??
```
1. Execute a API: dotnet run --project WakeCommerce.API
2. Acesse: http://localhost:5000/swagger
3. Teste interativamente cada endpoint
```

### Opção 2: Scripts Automatizados (Recomendado) ?

**Windows (PowerShell):**
```powershell
# Execute a API em um terminal
dotnet run --project WakeCommerce.API

# Em outro terminal, execute os testes
.\test-api.ps1
```

**Linux/Mac (Bash):**
```bash
# Execute a API em um terminal
dotnet run --project WakeCommerce.API

# Em outro terminal, execute os testes
chmod +x test-api.sh
./test-api.sh
```

### Opção 3: Postman/Insomnia ??
```
1. Importe WakeCommerce.postman_collection.json
2. Execute a coleção
3. Veja os resultados
```

### Opção 4: Comandos Manuais ???

**PowerShell - Criar um produto:**
```powershell
$body = @{
  name = "Notebook Dell"
    stock = 25
    price = 3500.00
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
-Method POST `
    -ContentType "application/json" `
    -Body $body
```

**cURL - Listar produtos:**
```bash
curl -X GET "http://localhost:5000/api/products"
```

---

## ?? Endpoints Disponíveis

| Método | Endpoint | Descrição |
|--------|----------|-----------|
| GET | `/api/products` | Listar todos os produtos |
| GET | `/api/products?searchTerm=X` | Buscar produtos por nome |
| GET | `/api/products?orderBy=price` | Listar ordenado |
| GET | `/api/products/{id}` | Buscar produto por ID |
| POST | `/api/products` | Criar novo produto |
| PUT | `/api/products/{id}` | Atualizar produto |
| DELETE | `/api/products/{id}` | Deletar produto |

---

## ?? Exemplos Rápidos

### Criar 5 produtos de uma vez (PowerShell):
```powershell
@(
@{ name = "Notebook Dell"; stock = 25; price = 3500.00 },
    @{ name = "Mouse Gamer"; stock = 100; price = 350.50 },
    @{ name = "Teclado Mecânico"; stock = 50; price = 599.99 },
    @{ name = "Monitor 4K"; stock = 15; price = 1899.00 },
    @{ name = "Webcam HD"; stock = 75; price = 450.00 }
) | ForEach-Object {
    $body = $_ | ConvertTo-Json
    Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
      -Method POST `
        -ContentType "application/json" `
        -Body $body
}
```

### Listar todos (PowerShell):
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/products" | Format-Table
```

### Buscar mais caro (PowerShell):
```powershell
(Invoke-RestMethod -Uri "http://localhost:5000/api/products?orderBy=price_desc")[0]
```

---

## ?? Validações Implementadas

Os scripts de teste validam:

### ? Casos de Sucesso
- [x] Criar produto válido ? 201 Created
- [x] Listar todos os produtos ? 200 OK
- [x] Buscar por ID existente ? 200 OK
- [x] Atualizar produto existente ? 200 OK
- [x] Deletar produto existente ? 204 No Content
- [x] Buscar com filtro ? 200 OK
- [x] Ordenação (name, price, stock, createdat) ? 200 OK

### ? Casos de Erro
- [x] Nome vazio ? 400 Bad Request
- [x] Preço negativo ? 400 Bad Request
- [x] Estoque negativo ? 400 Bad Request
- [x] Buscar ID inexistente ? 404 Not Found
- [x] Atualizar ID inexistente ? 404 Not Found
- [x] Deletar ID inexistente ? 404 Not Found

---

## ?? Parâmetros de Ordenação

| Parâmetro | Descrição |
|-----------|-----------|
| `name` | Ordena por nome (A-Z) |
| `name_desc` | Ordena por nome (Z-A) |
| `price` | Ordena por preço (menor ? maior) |
| `price_desc` | Ordena por preço (maior ? menor) |
| `stock` | Ordena por estoque (menor ? maior) |
| `stock_desc` | Ordena por estoque (maior ? menor) |
| `createdat` | Ordena por data criação (antigo ? novo) |
| `createdat_desc` | Ordena por data criação (novo ? antigo) |

---

## ?? Relatório de Testes

Após executar `test-api.ps1`, um arquivo JSON será gerado:
```
test-report-YYYYMMDD-HHMMSS.json
```

**Visualizar relatório:**
```powershell
Get-Content (Get-ChildItem -Filter "test-report-*.json" | 
    Sort-Object LastWriteTime -Descending | 
    Select-Object -First 1).Name | 
  ConvertFrom-Json | 
    Format-Table
```

---

## ?? Ordem Recomendada de Aprendizado

1. **Iniciante**: Comece com o Swagger UI
   - Acesse `http://localhost:5000/swagger`
   - Teste cada endpoint visualmente

2. **Intermediário**: Use comandos individuais
   - Consulte `QUICK_START.md`
 - Execute comandos PowerShell/cURL manualmente

3. **Avançado**: Execute scripts automatizados
   - Use `test-api.ps1` ou `test-api.sh`
   - Analise os relatórios gerados

4. **Profissional**: Integre com Postman/Insomnia
   - Importe a coleção
   - Crie seus próprios testes

---

## ?? Dicas Úteis

### Variável de Ambiente (PowerShell)
```powershell
$api = "http://localhost:5000/api/products"
Invoke-RestMethod -Uri $api
```

### Ver resposta formatada
```powershell
Invoke-RestMethod -Uri $api | ConvertTo-Json -Depth 3
```

### Contar produtos
```powershell
(Invoke-RestMethod -Uri $api).Count
```

### Loop de criação
```powershell
1..10 | ForEach-Object {
    $body = @{
    name = "Produto $_"
        stock = $_ * 5
        price = $_ * 100
    } | ConvertTo-Json
    
    Invoke-RestMethod -Uri $api `
      -Method POST `
 -ContentType "application/json" `
      -Body $body
}
```

---

## ?? Solução de Problemas

### Erro: "Connection refused"
```powershell
# Verifique se a API está rodando
dotnet run --project WakeCommerce.API
```

### Erro: "Script não pode ser executado"
```powershell
# Windows: Habilite execução de scripts
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Erro: "Permission denied" (Linux/Mac)
```bash
# Dê permissão de execução
chmod +x test-api.sh
```

### API retorna erro 500
```powershell
# Verifique os logs da aplicação
# Verifique se o banco de dados foi criado
```

---

## ?? Documentação Adicional

- **API_TEST_PAYLOADS.md**: Guia detalhado com todos os payloads
- **QUICK_START.md**: Comandos rápidos e práticos
- **Swagger UI**: `http://localhost:5000/swagger`
- **README.md**: Documentação geral do projeto

---

## ?? Próximos Passos

1. ? Execute os testes básicos
2. ? Entenda os endpoints
3. ? Teste casos de erro
4. ? Experimente ordenação e filtros
5. ? Crie seus próprios cenários de teste
6. ? Integre com CI/CD (opcional)

---

## ?? Contribuindo

Se encontrar bugs ou tiver sugestões:
1. Execute os testes automatizados
2. Documente o comportamento esperado vs. atual
3. Compartilhe os logs e relatórios gerados

---

## ?? Licença

Este projeto é parte do WakeCommerce e segue a mesma licença.

---

**Desenvolvido com ?? para facilitar seus testes!**

Para mais informações, consulte os arquivos individuais de documentação.
