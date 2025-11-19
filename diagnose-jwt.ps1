# Script de Diagnóstico JWT - WakeCommerce API

param(
    [string]$BaseUrl = "http://localhost:5000"
)

$ErrorActionPreference = "Continue"

Write-Host "`n????????????????????????????????????????????????????????????????" -ForegroundColor Cyan
Write-Host "?  ?? DIAGNÓSTICO JWT - WakeCommerce API        ?" -ForegroundColor Cyan
Write-Host "????????????????????????????????????????????????????????????????`n" -ForegroundColor Cyan

Write-Host "URL Base: $BaseUrl`n" -ForegroundColor White

# ====================================================================================
# TESTE 1: LOGIN
# ====================================================================================

Write-Host "1??  Testando Login..." -ForegroundColor Yellow
Write-Host "????????????????????????????????????????????????????????????????" -ForegroundColor Gray

$loginUrl = "$BaseUrl/api/auth/login"
$loginBody = @{
    username = "admin"
    password = "admin123"
} | ConvertTo-Json

Write-Host "Request:" -ForegroundColor DarkGray
Write-Host "  POST $loginUrl" -ForegroundColor Gray
Write-Host "  Body: $loginBody`n" -ForegroundColor Gray

try {
    $loginResponse = Invoke-WebRequest -Uri $loginUrl `
   -Method POST `
        -ContentType "application/json" `
        -Body $loginBody `
-ErrorAction Stop

    $login = $loginResponse.Content | ConvertFrom-Json
    $token = $login.token

 Write-Host "? Login Bem-Sucedido!" -ForegroundColor Green
    Write-Host "  Status: $($loginResponse.StatusCode)" -ForegroundColor Gray
    Write-Host "  Token: $($token.Substring(0, 50))..." -ForegroundColor Gray
    Write-Host "  Expira: $($login.expiresAt)`n" -ForegroundColor Gray
}
catch {
    Write-Host "? ERRO no Login!" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)`n" -ForegroundColor Red
    exit 1
}

# ====================================================================================
# TESTE 2: DECODIFICAR TOKEN (JWT.io format)
# ====================================================================================

Write-Host "2??  Analisando Token JWT..." -ForegroundColor Yellow
Write-Host "????????????????????????????????????????????????????????????????" -ForegroundColor Gray

$tokenParts = $token.Split('.')
if ($tokenParts.Length -eq 3) {
    Write-Host "? Token com estrutura válida (3 partes)" -ForegroundColor Green
    
    # Decodificar Header
    try {
        $headerBytes = [Convert]::FromBase64String($tokenParts[0] + "==")
        $headerJson = [System.Text.Encoding]::UTF8.GetString($headerBytes)
        Write-Host "`nHeader:" -ForegroundColor Cyan
        Write-Host $headerJson -ForegroundColor Gray
    }
    catch {
        Write-Host "`n??  Não foi possível decodificar header" -ForegroundColor Yellow
    }

    # Decodificar Payload
    try {
      $payloadBase64 = $tokenParts[1]
     # Adicionar padding se necessário
    while ($payloadBase64.Length % 4 -ne 0) {
$payloadBase64 += "="
        }
        $payloadBytes = [Convert]::FromBase64String($payloadBase64)
    $payloadJson = [System.Text.Encoding]::UTF8.GetString($payloadBytes)
     Write-Host "`nPayload:" -ForegroundColor Cyan
        Write-Host $payloadJson -ForegroundColor Gray
        
        $payload = $payloadJson | ConvertFrom-Json
      Write-Host "`nClaims Decodificados:" -ForegroundColor Cyan
        $payload.PSObject.Properties | ForEach-Object {
      Write-Host "  $($_.Name): $($_.Value)" -ForegroundColor Gray
        }
    }
    catch {
        Write-Host "`n??  Não foi possível decodificar payload: $($_.Exception.Message)" -ForegroundColor Yellow
    }
}
else {
    Write-Host "? Token com estrutura inválida!" -ForegroundColor Red
}

Write-Host ""

# ====================================================================================
# TESTE 3: TESTAR ENDPOINT SEM TOKEN (Deve dar 401)
# ====================================================================================

Write-Host "3??  Testando Endpoint SEM Token (deve retornar 401)..." -ForegroundColor Yellow
Write-Host "????????????????????????????????????????????????????????????????" -ForegroundColor Gray

$productsUrl = "$BaseUrl/api/products"

try {
    $response = Invoke-WebRequest -Uri $productsUrl -Method GET -ErrorAction Stop
    Write-Host "? ERRO: Deveria retornar 401!" -ForegroundColor Red
    Write-Host "  Status: $($response.StatusCode)" -ForegroundColor Red
}
catch {
    $statusCode = $_.Exception.Response.StatusCode.value__
    if ($statusCode -eq 401) {
     Write-Host "? Endpoint protegido corretamente (401 Unauthorized)`n" -ForegroundColor Green
    }
  else {
        Write-Host "??  Status inesperado: $statusCode" -ForegroundColor Yellow
        Write-Host "  $($_.Exception.Message)`n" -ForegroundColor Yellow
    }
}

# ====================================================================================
# TESTE 4: TESTAR COM TOKEN (Deve funcionar)
# ====================================================================================

Write-Host "4??  Testando Endpoint COM Token..." -ForegroundColor Yellow
Write-Host "????????????????????????????????????????????????????????????????" -ForegroundColor Gray

$headers = @{
    "Authorization" = "Bearer $token"
}

Write-Host "Request:" -ForegroundColor DarkGray
Write-Host "  GET $productsUrl" -ForegroundColor Gray
Write-Host "  Authorization: Bearer $($token.Substring(0, 50))...`n" -ForegroundColor Gray

try {
    $response = Invoke-WebRequest -Uri $productsUrl `
        -Method GET `
        -Headers $headers `
        -ErrorAction Stop

    Write-Host "? Autenticação Funcionando!" -ForegroundColor Green
    Write-Host "  Status: $($response.StatusCode)" -ForegroundColor Gray
    
    $products = $response.Content | ConvertFrom-Json
    Write-Host "  Produtos retornados: $($products.Count)`n" -ForegroundColor Gray
}
catch {
    $statusCode = $_.Exception.Response.StatusCode.value__
Write-Host "? ERRO: Autenticação Falhou!" -ForegroundColor Red
    Write-Host "  Status Code: $statusCode" -ForegroundColor Red
Write-Host "  Erro: $($_.Exception.Message)" -ForegroundColor Red
    
    if ($_.Exception.Response) {
        $reader = [System.IO.StreamReader]::new($_.Exception.Response.GetResponseStream())
      $responseBody = $reader.ReadToEnd()
   Write-Host "  Response Body: $responseBody" -ForegroundColor Red
    }
  
    Write-Host "`n?? DIAGNÓSTICO:" -ForegroundColor Yellow
    Write-Host "????????????????????????????????????????????????????????????????" -ForegroundColor Gray
    Write-Host "  1. Verifique se o token foi gerado corretamente" -ForegroundColor White
    Write-Host "  2. Verifique se o appsettings.json tem JwtSettings configurado" -ForegroundColor White
    Write-Host "  3. Verifique se UseAuthentication() está antes de UseAuthorization()" -ForegroundColor White
    Write-Host "  4. Verifique logs do servidor para mais detalhes" -ForegroundColor White
    Write-Host "  5. Tente decodificar o token em https://jwt.io" -ForegroundColor White
    Write-Host ""
}

# ====================================================================================
# TESTE 5: VERIFICAR CONFIGURAÇÕES
# ====================================================================================

Write-Host "5??  Verificando Configurações..." -ForegroundColor Yellow
Write-Host "????????????????????????????????????????????????????????????????" -ForegroundColor Gray

if (Test-Path "WakeCommerce.API/appsettings.json") {
    $appsettings = Get-Content "WakeCommerce.API/appsettings.json" | ConvertFrom-Json
    
    if ($appsettings.JwtSettings) {
        Write-Host "? JwtSettings encontrado" -ForegroundColor Green
Write-Host "  SecretKey: $($appsettings.JwtSettings.SecretKey.Substring(0, 20))..." -ForegroundColor Gray
   Write-Host "  Issuer: $($appsettings.JwtSettings.Issuer)" -ForegroundColor Gray
        Write-Host "  Audience: $($appsettings.JwtSettings.Audience)" -ForegroundColor Gray
    }
    else {
   Write-Host "? JwtSettings NÃO encontrado no appsettings.json!" -ForegroundColor Red
    }
}
else {
    Write-Host "??  appsettings.json não encontrado" -ForegroundColor Yellow
}

Write-Host "`n????????????????????????????????????????????????????????????????" -ForegroundColor Gray

Write-Host "`n?? DICA: Copie o token e teste em https://jwt.io" -ForegroundColor Cyan
Write-Host "Token completo:" -ForegroundColor DarkGray
Write-Host $token -ForegroundColor Gray

Write-Host "`n?? Para testar manualmente:" -ForegroundColor Cyan
Write-Host @"
`$headers = @{
    "Authorization" = "Bearer $token"
}
Invoke-RestMethod -Uri "$BaseUrl/api/products" -Headers `$headers
"@ -ForegroundColor Gray

Write-Host ""
