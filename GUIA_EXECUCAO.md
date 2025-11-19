# Guia de Execução - Wake Commerce API

## ?? Início Rápido

### Pré-requisitos
- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0) instalado

### Executar a API

```bash
# 1. Navegue até a pasta do projeto API
cd WakeCommerce.API

# 2. Execute a aplicação
dotnet run

# Ou compile e execute
dotnet build
dotnet run
```

A API estará disponível em:
- **HTTPS**: `https://localhost:7XXX`
- **HTTP**: `http://localhost:5XXX`
- **Swagger**: `https://localhost:7XXX/swagger`

### Executar Testes

```bash
# Todos os testes
dotnet test WakeCommerce.sln

# Apenas testes unitários
dotnet test WakeCommerce.Tests.Unit

# Apenas testes de integração
dotnet test WakeCommerce.Tests.Integration

# Com cobertura de código
dotnet test /p:CollectCoverage=true
```

## ?? Testando a API

### Via Swagger
1. Acesse `https://localhost:7XXX/swagger`
2. Explore e teste todos os endpoints interativamente

### Via cURL

#### Listar todos os produtos
```bash
curl -X GET "https://localhost:7XXX/api/products" -k
```

#### Listar produtos ordenados por preço (decrescente)
```bash
curl -X GET "https://localhost:7XXX/api/products?orderBy=price_desc" -k
```

#### Buscar produtos por nome
```bash
curl -X GET "https://localhost:7XXX/api/products?searchTerm=Logitech" -k
```

#### Obter produto específico
```bash
curl -X GET "https://localhost:7XXX/api/products/1" -k
```

#### Criar novo produto
```bash
curl -X POST "https://localhost:7XXX/api/products" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Headset Gamer",
    "stock": 15,
    "price": 350.00
  }' -k
```

#### Atualizar produto
```bash
curl -X PUT "https://localhost:7XXX/api/products/1" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Notebook Dell Atualizado",
    "stock": 20,
    "price": 4000.00
  }' -k
```

#### Deletar produto
```bash
curl -X DELETE "https://localhost:7XXX/api/products/1" -k
```

### Via PowerShell

#### Listar produtos
```powershell
Invoke-RestMethod -Uri "https://localhost:7XXX/api/products" -Method Get -SkipCertificateCheck
```

#### Criar produto
```powershell
$body = @{
    name = "Mouse Gamer"
    stock = 25
 price = 250.00
} | ConvertTo-Json

Invoke-RestMethod -Uri "https://localhost:7XXX/api/products" `
  -Method Post `
  -Body $body `
  -ContentType "application/json" `
  -SkipCertificateCheck
```

## ??? Banco de Dados

### SQLite
O projeto usa SQLite com Code-First:
- Arquivo do banco: `wakecommerce.db`
- Criado automaticamente na primeira execução
- Populado com 5 produtos iniciais

### Visualizar o banco de dados

#### Opção 1: DB Browser for SQLite
1. Baixe [DB Browser for SQLite](https://sqlitebrowser.org/)
2. Abra o arquivo `WakeCommerce.API/wakecommerce.db`

#### Opção 2: VS Code Extension
1. Instale a extensão "SQLite Viewer"
2. Abra o arquivo `wakecommerce.db`

### Resetar o banco de dados
```bash
# Deletar o arquivo do banco (Windows)
del WakeCommerce.API\wakecommerce.db

# Deletar o arquivo do banco (Linux/Mac)
rm WakeCommerce.API/wakecommerce.db

# Executar novamente a aplicação para recriar
cd WakeCommerce.API
dotnet run
```

## ?? Ordenação e Filtros

### Parâmetros de Ordenação (`orderBy`)
- `name` - Ordena por nome (A-Z)
- `name_desc` - Ordena por nome (Z-A)
- `stock` - Ordena por estoque (crescente)
- `stock_desc` - Ordena por estoque (decrescente)
- `price` - Ordena por preço (crescente)
- `price_desc` - Ordena por preço (decrescente)
- `createdat` - Ordena por data de criação (mais antigo)
- `createdat_desc` - Ordena por data de criação (mais recente)

### Busca (`searchTerm`)
Busca parcial (case-insensitive) no nome do produto.

### Exemplos Combinados
```bash
# Buscar "Mouse" ordenado por preço decrescente
GET /api/products?searchTerm=Mouse&orderBy=price_desc

# Produtos com "Logitech" no nome, ordenados por nome
GET /api/products?searchTerm=Logitech&orderBy=name
```

## ?? Validações

A API valida automaticamente:
- ? Nome do produto não pode ser vazio
- ? Nome do produto máximo 200 caracteres
- ? Preço não pode ser negativo
- ? Estoque não pode ser negativo

Exemplo de erro:
```json
{
  "message": "O valor do produto não pode ser negativo."
}
```

## ?? Troubleshooting

### Porta já em uso
Altere a porta em `WakeCommerce.API/Properties/launchSettings.json`

### Erro de certificado SSL
Use a opção `-k` no cURL ou `-SkipCertificateCheck` no PowerShell

### Banco de dados corrompido
Delete o arquivo `wakecommerce.db` e execute novamente

## ?? Estrutura de Resposta

### ProductDto
```json
{
  "id": 1,
  "name": "Notebook Dell",
  "stock": 15,
  "price": 3500.00,
  "createdAt": "2024-01-01T00:00:00Z",
  "updatedAt": null
}
```

## ?? Próximos Passos

Após executar a API com sucesso:

1. ? Explore os endpoints via Swagger
2. ? Execute os testes
3. ? Inspecione o banco de dados
4. ? Teste as validações
5. ? Experimente ordenações e filtros
