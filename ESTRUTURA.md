# Estrutura do Projeto Wake Commerce

```
WakeCommerce/
?
??? .github/
?   ??? workflows/
?       ??? dotnet.yml   # GitHub Actions CI/CD
?
??? WakeCommerce.API/     # Camada de Apresentação
?   ??? Controllers/
?   ?   ??? ProductsController.cs     # Controller REST para Produtos
???? Program.cs          # Configuração da aplicação
?   ??? appsettings.json   # Configurações da aplicação
?   ??? appsettings.Development.json    # Configurações de desenvolvimento
?   ??? WakeCommerce.API.csproj                # Arquivo de projeto
?
??? WakeCommerce.Application/     # Camada de Aplicação
?   ??? DTOs/
?   ?   ??? ProductDto.cs           # Data Transfer Objects
?   ??? Services/
?   ?   ??? IProductService.cs          # Interface do serviço
?   ?   ??? ProductService.cs      # Implementação do serviço
?   ??? WakeCommerce.Application.csproj        # Arquivo de projeto
?
??? WakeCommerce.Domain/            # Camada de Domínio
?   ??? Entities/
?   ?   ??? Product.cs # Entidade de domínio com validações
?   ??? Interfaces/
?   ?   ??? IProductRepository.cs              # Interface do repositório
?   ??? WakeCommerce.Domain.csproj             # Arquivo de projeto
?
??? WakeCommerce.Infrastructure/                # Camada de Infraestrutura
? ??? Data/
?   ?   ??? ApplicationDbContext.cs            # DbContext do EF Core
?   ??? Repositories/
?   ?   ??? ProductRepository.cs         # Implementação do repositório
?   ??? WakeCommerce.Infrastructure.csproj     # Arquivo de projeto
?
??? WakeCommerce.Tests.Unit/          # Testes Unitários
?   ??? Domain/
?   ?   ??? ProductTests.cs    # Testes da entidade Product
? ??? Application/
?   ?   ??? ProductServiceTests.cs  # Testes do ProductService
?   ??? WakeCommerce.Tests.Unit.csproj         # Arquivo de projeto
?
??? WakeCommerce.Tests.Integration/  # Testes de Integração
?   ??? ProductsControllerTests.cs             # Testes end-to-end da API
?   ??? WakeCommerce.Tests.Integration.csproj  # Arquivo de projeto
?
??? .gitignore  # Arquivos ignorados pelo Git
??? README.md                # Documentação do projeto
??? WakeCommerce.sln    # Arquivo de solução
```

## Descrição das Camadas

### ?? **Domain (Camada de Domínio)**
- **Responsabilidade**: Contém a lógica de negócio e regras do domínio
- **Dependências**: Nenhuma (núcleo da aplicação)
- **Conteúdo**:
  - Entidades com validações de negócio
  - Interfaces de repositórios (contratos)
  - Regras de domínio

### ?? **Application (Camada de Aplicação)**
- **Responsabilidade**: Orquestra a lógica de aplicação
- **Dependências**: Domain
- **Conteúdo**:
  - Serviços de aplicação
  - DTOs para transferência de dados
  - Interfaces de serviços

### ??? **Infrastructure (Camada de Infraestrutura)**
- **Responsabilidade**: Implementa acesso a dados e serviços externos
- **Dependências**: Domain
- **Conteúdo**:
  - DbContext do Entity Framework
  - Implementação de repositórios
  - Configurações de banco de dados
  - Migrations

### ?? **API (Camada de Apresentação)**
- **Responsabilidade**: Expõe endpoints REST
- **Dependências**: Application, Infrastructure
- **Conteúdo**:
  - Controllers
  - Configuração de DI
  - Middleware
  - Swagger

### ?? **Tests.Unit (Testes Unitários)**
- **Responsabilidade**: Testa unidades isoladas de código
- **Dependências**: Domain, Application
- **Conteúdo**:
  - Testes de entidades
  - Testes de serviços com mocks
  - Validações de regras de negócio

### ?? **Tests.Integration (Testes de Integração)**
- **Responsabilidade**: Testa a aplicação completa
- **Dependências**: API
- **Conteúdo**:
  - Testes end-to-end da API
  - Testes com banco em memória
  - Validação de endpoints

## Fluxo de Dependências

```
API ? Application ? Domain
     ?
Infrastructure ? Domain
```

**Princípio**: As camadas internas (Domain) não conhecem as externas (API, Infrastructure).
