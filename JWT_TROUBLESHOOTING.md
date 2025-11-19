# ?? Troubleshooting - JWT 401 Unauthorized

## ?? Problema Comum: Token Gerado mas Retorna 401

### ? **Checklist de Verificação**

Execute os seguintes passos na ordem:

---

## 1?? **Executar Diagnóstico Automático**

```powershell
.\diagnose-jwt.ps1
```

Este script irá:
- ? Fazer login e obter token
- ? Decodificar e mostrar o payload
- ? Testar endpoint sem token
- ? Testar endpoint com token
- ? Verificar configurações

---

## 2?? **Verificar Formato do Header**

### ? **Errado**:
```http
Authorization: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### ? **Correto**:
```http
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Importante**: Tem que ter `Bearer ` (com espaço) antes do token!

---

## 3?? **Testar Token no JWT.io**

1. Acesse: https://jwt.io/
2. Cole seu token no campo "Encoded"
3. Verifique o payload decodificado
4. Verifique se tem os claims: `name`, `sub`, `exp`, `iss`, `aud`

**Exemplo de payload esperado**:
```json
{
  "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name": "admin",
  "sub": "admin",
  "jti": "unique-guid",
  "exp": 1705751100,
  "iss": "WakeCommerce",
  "aud": "WakeCommerce"
}
```

---

## 4?? **Rebuild do Docker**

Se estiver usando Docker, o problema pode ser cache:

```powershell
# Parar containers
docker-compose down

# Rebuild SEM cache
docker-compose build --no-cache

# Iniciar
docker-compose up -d

# Ver logs
docker-compose logs -f wakecommerce-api
```

---

## 5?? **Verificar appsettings.json no Container**

```powershell
# Acessar container
docker-compose exec wakecommerce-api /bin/bash

# Ver configurações
cat appsettings.json

# Sair
exit
```

**Deve ter**:
```json
{
  "JwtSettings": {
"SecretKey": "WakeCommerce_SuperSecretKey_2024_MinimumLength32Characters!",
    "Issuer": "WakeCommerce",
    "Audience": "WakeCommerce"
  }
}
```

---

## 6?? **Verificar Ordem dos Middlewares**

No `Program.cs`, a ordem **IMPORTA**:

### ? **Errado**:
```csharp
app.UseAuthorization();  // ? Authorization ANTES
app.UseAuthentication(); // ? Authentication DEPOIS
```

### ? **Correto**:
```csharp
app.UseAuthentication(); // ? Authentication PRIMEIRO
app.UseAuthorization();  // ? Authorization DEPOIS
```

---

## 7?? **Testar Manualmente com PowerShell**

```powershell
# 1. Login
$loginResponse = Invoke-RestMethod -Uri "http://localhost:5000/api/auth/login" `
    -Method POST `
    -ContentType "application/json" `
    -Body '{"username":"admin","password":"admin123"}'

$token = $loginResponse.token
Write-Host "Token: $token"

# 2. Testar com token
$headers = @{
    "Authorization" = "Bearer $token"
}

Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
    -Method GET `
    -Headers $headers
```

Se **ainda der erro**, pegue a mensagem exata:

```powershell
try {
    Invoke-RestMethod -Uri "http://localhost:5000/api/products" `
    -Method GET `
        -Headers $headers
}
catch {
    Write-Host "Status Code: $($_.Exception.Response.StatusCode.value__)"
    Write-Host "Erro: $($_.Exception.Message)"
    
    # Ver resposta completa
$reader = [System.IO.StreamReader]::new($_.Exception.Response.GetResponseStream())
    $responseBody = $reader.ReadToEnd()
    Write-Host "Response: $responseBody"
}
```

---

## 8?? **Verificar Logs do Servidor**

### Docker:
```powershell
docker-compose logs -f wakecommerce-api
```

### Local:
Verifique o console onde está rodando `dotnet run`

**Procure por**:
- ? `Bearer was not authenticated`
- ? `IDX10223: Lifetime validation failed`
- ? `IDX10214: Audience validation failed`
- ? `IDX10205: Issuer validation failed`

---

## 9?? **Problemas Conhecidos e Soluções**

### **Problema 1: Token Expirado**

**Erro**: `IDX10223: Lifetime validation failed`

**Solução**:
```powershell
# Gerar novo token
$loginResponse = Invoke-RestMethod -Uri "http://localhost:5000/api/auth/login" `
-Method POST `
  -ContentType "application/json" `
    -Body '{"username":"admin","password":"admin123"}'
```

---

### **Problema 2: SecretKey Diferente**

**Causa**: SecretKey no `appsettings.json` diferente do usado para gerar o token

**Solução**:
```powershell
# 1. Verificar appsettings.json
Get-Content WakeCommerce.API/appsettings.json | Select-String "SecretKey"

# 2. Rebuild
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

---

### **Problema 3: Issuer/Audience Inválido**

**Erro**: `IDX10214: Audience validation failed` ou `IDX10205: Issuer validation failed`

**Solução**: Verificar se `appsettings.json` tem:
```json
{
  "JwtSettings": {
    "Issuer": "WakeCommerce",
    "Audience": "WakeCommerce"
  }
}
```

---

### **Problema 4: ClockSkew**

**Causa**: Diferença de horário entre servidor e cliente

**Solução**: No `Program.cs`, já temos `ClockSkew = TimeSpan.Zero`

---

### **Problema 5: CORS**

**Erro**: `Access-Control-Allow-Origin` em navegador

**Solução**: Já está configurado no `Program.cs`:
```csharp
app.UseCors("AllowAll");
```

---

## ?? **Teste Completo no Swagger**

1. Acesse: http://localhost:5000/swagger
2. Expanda `POST /api/auth/login`
3. Clique em "Try it out"
4. Body:
   ```json
   {
     "username": "admin",
   "password": "admin123"
   }
   ```
5. Execute
6. **COPIE O TOKEN COMPLETO** (não apenas parte dele)
7. Clique no botão **"Authorize"** (cadeado verde no topo)
8. Cole: `Bearer <TOKEN_COMPLETO>`
9. Clique "Authorize"
10. Teste qualquer endpoint de `/api/products`

---

## ?? **Debug Avançado**

Se nada funcionou, adicione logs no `Program.cs`:

```csharp
.AddJwtBearer(options =>
{
    options.Events = new JwtBearerEvents
    {
        OnAuthenticationFailed = context =>
        {
     Console.WriteLine($"? Auth Failed: {context.Exception.Message}");
       return Task.CompletedTask;
},
        OnTokenValidated = context =>
        {
        Console.WriteLine($"? Token Validated: {context.Principal?.Identity?.Name}");
      return Task.CompletedTask;
        },
        OnMessageReceived = context =>
        {
    Console.WriteLine($"?? Token Received: {context.Token?.Substring(0, 50)}...");
      return Task.CompletedTask;
      }
    };
    
    // ... resto das configurações
});
```

Rebuild e veja os logs.

---

## ?? **Checklist Final**

- [ ] Token tem prefixo `Bearer ` (com espaço)
- [ ] Token não está expirado (5 minutos)
- [ ] appsettings.json tem JwtSettings correto
- [ ] Docker foi rebuild com `--no-cache`
- [ ] UseAuthentication() vem ANTES de UseAuthorization()
- [ ] Token decodifica corretamente em jwt.io
- [ ] Logs do servidor não mostram erros
- [ ] Testou no Swagger com botão Authorize
- [ ] Testou com script diagnose-jwt.ps1

---

## ?? **Ainda Não Funciona?**

Execute este comando e mande a saída:

```powershell
.\diagnose-jwt.ps1 > diagnostico.txt
Get-Content diagnostico.txt
```

Ou veja os logs do Docker:

```powershell
docker-compose logs wakecommerce-api > logs.txt
Get-Content logs.txt | Select-String -Pattern "401|Unauthorized|Bearer|JWT|Auth"
```

---

**99% dos problemas de JWT 401 são resolvidos com um destes passos! ??**
