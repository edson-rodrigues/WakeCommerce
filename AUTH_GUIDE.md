# ?? Autenticação JWT - WakeCommerce API

## ?? Visão Geral

A WakeCommerce API utiliza autenticação **JWT (JSON Web Token)** para proteger os endpoints.

- **Token Expiration**: 5 minutos
- **Algorithm**: HS256 (HMAC-SHA256)
- **Protected Endpoints**: Todos os endpoints de `/api/products`

---

## ?? Como Autenticar

### 1?? Fazer Login

**Endpoint**: `POST /api/auth/login`

**Request Body**:
```json
{
  "username": "admin",
  "password": "admin123"
}
```

**Response (200 OK)**:
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresAt": "2024-01-20T10:35:00Z"
}
```

**Response (401 Unauthorized)**:
```json
{
  "message": "Usuário ou senha inválidos."
}
```

### 2?? Usar o Token

Adicione o token no header `Authorization` de todas as requisições:

```http
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

---

## ?? Usuários Disponíveis

| Username | Password | Descrição |
|----------|----------|-----------|
| `admin` | `admin123` | Administrador |
| `user` | `user123` | Usuário padrão |

> ?? **Nota**: Em produção, use um sistema de gerenciamento de usuários adequado com senhas criptografadas.

---

## ?? Exemplos de Uso

### cURL

```bash
# 1. Login
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}'

# 2. Usar token (substitua <TOKEN> pelo token recebido)
curl -X GET http://localhost:5000/api/products \
  -H "Authorization: Bearer <TOKEN>"
```

### PowerShell

```powershell
# 1. Login
$loginResponse = Invoke-RestMethod -Uri "http://localhost:5000/api/auth/login" `
    -Method POST `
    -ContentType "application/json" `
    -Body '{"username":"admin","password":"admin123"}'

$token = $loginResponse.token

# 2. Usar token
$headers = @{
    "Authorization" = "Bearer $token"
}

Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
 -Method GET `
    -Headers $headers
```

### JavaScript/Fetch

```javascript
// 1. Login
const loginResponse = await fetch('http://localhost:5000/api/auth/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ username: 'admin', password: 'admin123' })
});

const { token } = await loginResponse.json();

// 2. Usar token
const productsResponse = await fetch('http://localhost:5000/api/products', {
    headers: { 'Authorization': `Bearer ${token}` }
});

const products = await productsResponse.json();
```

### C# / HttpClient

```csharp
using System.Net.Http.Json;

// 1. Login
var loginRequest = new { username = "admin", password = "admin123" };
var loginResponse = await client.PostAsJsonAsync("/api/auth/login", loginRequest);
var login = await loginResponse.Content.ReadFromJsonAsync<LoginResponse>();

// 2. Usar token
client.DefaultRequestHeaders.Authorization = 
    new AuthenticationHeaderValue("Bearer", login.Token);

var products = await client.GetFromJsonAsync<List<ProductDto>>("/api/products");
```

---

## ?? Testar no Swagger

1. Acesse http://localhost:5000/swagger
2. Clique no botão **"Authorize"** (cadeado verde no topo)
3. No campo "Value", insira:
   ```
   Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
   ```
   (Substitua pelo token recebido do login)
4. Clique em **"Authorize"** e depois **"Close"**
5. Agora todos os endpoints funcionarão com autenticação

**Ou use o endpoint `/api/auth/login` direto no Swagger**:
1. Expanda `POST /api/auth/login`
2. Clique em "Try it out"
3. Insira as credenciais
4. Execute
5. Copie o token da resposta
6. Use no botão "Authorize"

---

## ?? Expiração do Token

- **Duração**: 5 minutos
- **Campo**: `expiresAt` na resposta do login
- **Comportamento**: Após expiração, retorna `401 Unauthorized`

### Renovar Token

Faça login novamente para obter um novo token:

```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}'
```

---

## ??? Endpoints Protegidos

Todos os endpoints de produtos requerem autenticação:

| Método | Endpoint | Autenticação |
|--------|----------|--------------|
| GET | `/api/products` | ? Requerida |
| GET | `/api/products/{id}` | ? Requerida |
| POST | `/api/products` | ? Requerida |
| PUT | `/api/products/{id}` | ? Requerida |
| DELETE | `/api/products/{id}` | ? Requerida |
| POST | `/api/auth/login` | ? Público |

---

## ?? Configuração

### appsettings.json

```json
{
  "JwtSettings": {
    "SecretKey": "WakeCommerce_SuperSecretKey_2024_MinimumLength32Characters!",
    "Issuer": "WakeCommerce",
    "Audience": "WakeCommerce"
  }
}
```

> ?? **Segurança**: Em produção, armazene a `SecretKey` em variáveis de ambiente ou Azure Key Vault.

### Variável de Ambiente

```bash
export JwtSettings__SecretKey="sua-chave-super-secreta-aqui"
```

---

## ?? Troubleshooting

### 401 Unauthorized

**Causas comuns**:
1. Token não enviado
2. Token inválido
3. Token expirado
4. Formato incorreto (faltando "Bearer ")

**Solução**:
```bash
# Verificar formato correto
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
#            ^^^^^^ Espaço importante!
```

### Token expirado

**Erro**:
```json
{
  "message": "Não autorizado"
}
```

**Solução**: Faça login novamente para obter novo token.

### Credenciais inválidas

**Erro**:
```json
{
  "message": "Usuário ou senha inválidos."
}
```

**Solução**: Verifique username e password.

---

## ?? Testes

### Teste Manual Completo

```bash
# 1. Login
TOKEN=$(curl -s -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}' \
  | jq -r '.token')

# 2. Listar produtos
curl -X GET http://localhost:5000/api/products \
  -H "Authorization: Bearer $TOKEN"

# 3. Criar produto
curl -X POST http://localhost:5000/api/products \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name":"Produto Teste","stock":10,"price":100.00}'
```

### Executar Testes Automatizados

```bash
# Testes unitários
dotnet test WakeCommerce.Tests.Unit

# Testes de integração (incluindo autenticação)
dotnet test WakeCommerce.Tests.Integration

# Todos os testes
dotnet test
```

---

## ?? Estrutura do Token JWT

### Header
```json
{
  "alg": "HS256",
  "typ": "JWT"
}
```

### Payload
```json
{
  "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name": "admin",
  "sub": "admin",
  "jti": "unique-id",
  "exp": 1705751100,
  "iss": "WakeCommerce",
  "aud": "WakeCommerce"
}
```

### Claims Incluídos

| Claim | Descrição |
|-------|-----------|
| `name` | Nome do usuário |
| `sub` | Subject (username) |
| `jti` | JWT ID (único) |
| `exp` | Expiração (Unix timestamp) |
| `iss` | Issuer (WakeCommerce) |
| `aud` | Audience (WakeCommerce) |

---

## ?? Boas Práticas de Segurança

### ? Faça

- Use HTTPS em produção
- Armazene o token de forma segura (não em localStorage em produção)
- Use variáveis de ambiente para SecretKey
- Implemente refresh tokens para sessões longas
- Adicione rate limiting no endpoint de login
- Use senhas fortes criptografadas (bcrypt)

### ? Não Faça

- Não exponha a SecretKey no código
- Não use tokens com duração muito longa
- Não armazene senhas em texto plano
- Não ignore validação de token
- Não commite credenciais no Git

---

## ?? Recursos Adicionais

- [JWT.io](https://jwt.io/) - Decodificar e validar tokens
- [RFC 7519](https://datatracker.ietf.org/doc/html/rfc7519) - Especificação JWT
- [OWASP JWT Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/JSON_Web_Token_for_Java_Cheat_Sheet.html)

---

**Autenticação configurada e pronta para uso! ??**
