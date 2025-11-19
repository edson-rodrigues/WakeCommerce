# ?? Docker - WakeCommerce API

## ?? Visão Geral

Este projeto usa **Docker Compose** para executar a aplicação em um ambiente completamente dockerizado.

---

## ?? Como Usar

### Iniciar a Aplicação

```bash
docker-compose up -d
```

### Acessar a API

- **API**: http://localhost:5000
- **Swagger**: http://localhost:5000/swagger

### Parar a Aplicação

```bash
docker-compose down
```

### Ver Logs

```bash
docker-compose logs -f
```

### Reconstruir e Iniciar

```bash
docker-compose up -d --build
```

---

## ?? Arquivos Docker

### `Dockerfile`
Localização: `WakeCommerce.API/Dockerfile`

Multi-stage build otimizado para produção:
- **Build**: Restaura dependências e compila
- **Publish**: Gera pacote otimizado
- **Runtime**: Imagem final apenas com runtime .NET 8

### `docker-compose.yml`
Orquestração completa do ambiente:
- ? Container da API
- ? Volume persistente para banco de dados SQLite
- ? Rede Docker dedicada
- ? Restart automático

### `.dockerignore`
Otimiza o build ignorando arquivos desnecessários (bin/, obj/, etc.)

---

## ?? Configuração

### Variáveis de Ambiente

Configuradas no `docker-compose.yml`:

| Variável | Valor | Descrição |
|----------|-------|-----------|
| `ASPNETCORE_ENVIRONMENT` | Development | Ambiente da aplicação |
| `ASPNETCORE_URLS` | http://+:8080 | URL interna do container |
| `ConnectionStrings__DefaultConnection` | Data Source=/app/data/wakecommerce.db | Banco SQLite |

### Portas

| Host | Container | Protocolo |
|------|-----------|-----------|
| 5000 | 8080 | HTTP |
| 5001 | 8081 | HTTPS |

### Volumes

- **wakecommerce-data**: Persiste o banco de dados SQLite
  - Caminho no container: `/app/data/`
  - Arquivo: `wakecommerce.db`

---

## ?? Comandos Úteis

### Desenvolvimento

```bash
# Build e iniciar
docker-compose up -d --build

# Ver logs em tempo real
docker-compose logs -f wakecommerce-api

# Acessar shell do container
docker-compose exec wakecommerce-api /bin/bash

# Reiniciar apenas a API
docker-compose restart wakecommerce-api

# Parar sem remover volumes
docker-compose stop
```

### Manutenção

```bash
# Parar e remover tudo (mantém volumes)
docker-compose down

# Parar e remover TUDO incluindo volumes (apaga banco!)
docker-compose down -v

# Ver status dos containers
docker-compose ps

# Ver uso de recursos
docker stats
```

### Limpeza

```bash
# Limpar containers parados
docker container prune -f

# Limpar imagens não utilizadas
docker image prune -a -f

# Limpar volumes não utilizados (cuidado!)
docker volume prune -f

# Limpar tudo (sistema completo)
docker system prune -a --volumes -f
```

---

## ?? Troubleshooting

### Container não inicia

```bash
# Ver logs detalhados
docker-compose logs wakecommerce-api

# Ver últimas 50 linhas
docker-compose logs --tail=50 wakecommerce-api
```

### Porta em uso

Altere a porta no `docker-compose.yml`:
```yaml
ports:
  - "5002:8080"  # Mude de 5000 para 5002
```

### Banco de dados corrompido

```bash
# Parar containers
docker-compose down

# Remover volume do banco
docker volume rm products_wakecommerce-data

# Reiniciar (banco será recriado)
docker-compose up -d
```

### Build muito lento

```bash
# Build sem cache
docker-compose build --no-cache

# Ou limpar cache do Docker
docker builder prune -a -f
```

### Erro de conexão "connection refused"

Verifique se:
1. Container está rodando: `docker-compose ps`
2. Porta está correta: `docker-compose port wakecommerce-api 8080`
3. Firewall não está bloqueando

### Mudanças no código não aparecem

```bash
# Rebuild completo
docker-compose down
docker-compose up -d --build
```

---

## ?? Persistência de Dados

O banco de dados SQLite é armazenado em um **volume Docker** nomeado `wakecommerce-data`.

### Backup do Banco de Dados

```bash
# Copiar banco do container para host
docker cp $(docker-compose ps -q wakecommerce-api):/app/data/wakecommerce.db ./backup.db

# Restaurar banco do host para container
docker cp ./backup.db $(docker-compose ps -q wakecommerce-api):/app/data/wakecommerce.db
```

### Ver Volumes

```bash
# Listar volumes
docker volume ls

# Inspecionar volume
docker volume inspect products_wakecommerce-data

# Ver tamanho do volume
docker system df -v | grep wakecommerce-data
```

---

## ?? Desenvolvimento Local vs Docker

### Desenvolvimento Local (sem Docker)

```bash
# Executar diretamente
dotnet run --project WakeCommerce.API

# Acessar
http://localhost:49744/swagger
```

**Características:**
- ? Hot reload automático
- ? Debug com breakpoints
- ? Banco local em `WakeCommerce.API/`
- ?? Requer .NET 8 SDK instalado

### Docker Compose

```bash
# Executar via Docker
docker-compose up -d

# Acessar
http://localhost:5000/swagger
```

**Características:**
- ? Ambiente isolado e reproduzível
- ? Sem dependências locais
- ? Ideal para testes e deploy
- ?? Sem hot reload (requer rebuild)

---

## ?? Estrutura do Projeto Docker

```
WakeCommerce/
??? WakeCommerce.API/
?   ??? Dockerfile      ? Build da API
??? docker-compose.yml ? Orquestração
??? .dockerignore        ? Otimização
??? DOCKER_GUIDE.md         ? Este arquivo
```

---

## ?? Boas Práticas

### ? Faça

- Use `docker-compose up -d` para rodar em background
- Use volumes para dados importantes
- Verifique logs regularmente: `docker-compose logs -f`
- Faça backup do banco antes de `docker-compose down -v`
- Use `.dockerignore` para builds mais rápidos

### ? Não Faça

- Não use `latest` em produção (especifique versões)
- Não exponha portas desnecessárias
- Não ignore os logs de erro
- Não delete volumes sem backup: `down -v` apaga dados!
- Não commite arquivos `.db` no Git

---

## ?? Segurança

### Produção

Para deploy em produção, considere:

1. **Variáveis de Ambiente**
   - Use `.env` file ou secrets
   - Não hardcode credenciais

2. **HTTPS**
   - Configure certificados SSL
   - Use reverse proxy (nginx, traefik)

3. **Volumes**
   - Backups automáticos
   - Permissões corretas

4. **Network**
   - Isole containers
   - Use redes internas

---

## ?? Recursos

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose](https://docs.docker.com/compose/)
- [.NET Docker Images](https://hub.docker.com/_/microsoft-dotnet)
- [Best Practices](https://docs.docker.com/develop/dev-best-practices/)

---

## ?? Suporte Rápido

| Problema | Comando |
|----------|---------|
| Container não inicia | `docker-compose logs wakecommerce-api` |
| Porta em uso | Mudar porta no `docker-compose.yml` |
| Banco corrompido | `docker-compose down -v && docker-compose up -d` |
| Build lento | `docker-compose build --no-cache` |
| Ver uso de memória | `docker stats` |

---

**Desenvolvido para facilitar o deploy com Docker! ??**
