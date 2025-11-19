# Wake Commerce API

API REST para gerenciamento de produtos desenvolvida com .NET 8, seguindo princ�pios de Clean Architecture e boas pr�ticas de desenvolvimento.

## ?? Tecnologias Utilizadas

- **.NET 8** - Framework principal
- **Entity Framework Core 8.0** - ORM para acesso a dados
- **SQLite** - Banco de dados
- **Swagger/OpenAPI** - Documenta��o da API
- **xUnit** - Framework de testes
- **Moq** - Biblioteca para mocking em testes unit�rios

## ?? Funcionalidades

A API oferece opera��es CRUD completas para produtos:

- ? **Criar** um produto
- ? **Atualizar** um produto existente
- ? **Deletar** um produto
- ? **Listar** todos os produtos
  - Visualizar um produto espec�fico por ID
  - Ordenar produtos por diferentes campos (nome, estoque, pre�o, data de cria��o)
  - Buscar produtos pelo nome

### Valida��es Implementadas

- O valor do produto n�o pode ser negativo
- O estoque n�o pode ser negativo
- O nome do produto � obrigat�rio e n�o pode ultrapassar 200 caracteres

## ??? Arquitetura do Projeto

O projeto segue os princ�pios de **Clean Architecture**, dividido em camadas bem definidas:

```
WakeCommerce/
??? WakeCommerce.API/   # Camada de apresenta��o (Controllers, Program.cs)
??? WakeCommerce.Application/      # Camada de aplica��o (Services, DTOs)
??? WakeCommerce.Domain/     # Camada de dom�nio (Entities, Interfaces)
??? WakeCommerce.Infrastructure/   # Camada de infraestrutura (DbContext, Repositories)
??? WakeCommerce.Tests.Unit/ # Testes unit�rios
??? WakeCommerce.Tests.Integration/# Testes de integra��o
```

### Descri��o dos Projetos

#### **WakeCommerce.API**
- Ponto de entrada da aplica��o
- Controllers REST
- Configura��o de inje��o de depend�ncia
- Swagger para documenta��o

#### **WakeCommerce.Application**
- L�gica de aplica��o
- Servi�os de neg�cio
- DTOs (Data Transfer Objects)
- Interfaces de servi�os

#### **WakeCommerce.Domain**
- N�cleo do neg�cio
- Entidades de dom�nio com valida��es
- Interfaces de reposit�rios
- Regras de neg�cio

#### **WakeCommerce.Infrastructure**
- Implementa��o de acesso a dados
- DbContext do Entity Framework
- Reposit�rios
- Configura��es de banco de dados

#### **WakeCommerce.Tests.Unit**
- Testes unit�rios das entidades e servi�os
- Utiliza Moq para simular depend�ncias
- Cobertura de valida��es e regras de neg�cio

#### **WakeCommerce.Tests.Integration**
- Testes end-to-end da API
- Utiliza WebApplicationFactory
- Banco de dados em mem�ria para testes

## ??? Banco de Dados

### Abordagem: Code-First

O projeto utiliza **Entity Framework Core** com abordagem **Code-First**, onde:

1. As entidades s�o definidas em c�digo C#
2. O EF Core gera automaticamente o banco de dados
3. Migrations s�o criadas a partir das mudan�as nas entidades

### Entidade Product

```csharp
public class Product
{
public int Id { get; set; }
    public string Name { get; set; }
    public int Stock { get; set; }
    public decimal Price { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
}
```

### Seed de Dados

O banco � automaticamente populado com 5 produtos ao iniciar a aplica��o:

1. Notebook Dell Inspiron - Estoque: 15 - R$ 3.500,00
2. Mouse Logitech MX Master - Estoque: 50 - R$ 450,00
3. Teclado Mec�nico Keychron K2 - Estoque: 30 - R$ 650,00
4. Monitor LG UltraWide 29" - Estoque: 10 - R$ 1.800,00
5. Webcam Logitech C920 - Estoque: 25 - R$ 550,00

## ?? Como Executar

### Pr�-requisitos

- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0)

### Passos

1. **Clone o reposit�rio**
   ```bash
   git clone https://github.com/seu-usuario/wake-commerce.git
   cd wake-commerce
   ```

2. **Restaure as depend�ncias**
   ```bash
   dotnet restore
   ```

3. **Execute a aplica��o**
   ```bash
dotnet run --project WakeCommerce.API
   ```

4. **Acesse a documenta��o Swagger**
   ```
   https://localhost:7XXX/swagger
   ```

O banco de dados SQLite ser� criado automaticamente na primeira execu��o.

## ?? Executar Testes

### Todos os testes
```bash
dotnet test
```

### Apenas testes unit�rios
```bash
dotnet test WakeCommerce.Tests.Unit
```

### Apenas testes de integra��o
```bash
dotnet test WakeCommerce.Tests.Integration
```

## ?? Endpoints da API

### Listar todos os produtos
```http
GET /api/products
```

**Query Parameters:**
- `orderBy` (opcional): Campo para ordena��o (name, stock, price, createdat). Adicione `_desc` para ordem decrescente
- `searchTerm` (opcional): Termo para buscar no nome do produto

**Exemplos:**
```http
GET /api/products?orderBy=price_desc
GET /api/products?searchTerm=Logitech
GET /api/products?orderBy=name&searchTerm=Mouse
```

### Obter produto por ID
```http
GET /api/products/{id}
```

### Criar produto
```http
POST /api/products
Content-Type: application/json

{
  "name": "Notebook Gamer",
  "stock": 5,
  "price": 5500.00
}
```

### Atualizar produto
```http
PUT /api/products/{id}
Content-Type: application/json

{
  "name": "Notebook Gamer Pro",
  "stock": 3,
  "price": 6500.00
}
```

### Deletar produto
```http
DELETE /api/products/{id}
```

## ?? Padr�es de Projeto Utilizados

- **Repository Pattern**: Abstra��o da camada de acesso a dados
- **Dependency Injection**: Invers�o de controle e baixo acoplamento
- **DTO Pattern**: Separa��o entre modelos de dom�nio e transfer�ncia de dados
- **Factory Pattern**: Utilizado no EF Core para cria��o do DbContext
- **Builder Pattern**: Configura��o da aplica��o no Program.cs

## ?? CI/CD

O projeto possui pipeline automatizado com **GitHub Actions** que:

- ? Executa em cada push ou pull request
- ? Restaura depend�ncias
- ? Compila o projeto
- ? Executa testes unit�rios
- ? Executa testes de integra��o
- ? Gera relat�rio de testes

## ?? Licen�a

Este projeto foi desenvolvido como parte de um desafio t�cnico.

## ?? Autor

Desenvolvido para o processo seletivo da Wake Commerce.
