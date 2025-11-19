$dockerComposeContent = @"
version: '3.8'

services:
  wakecommerce-api:
 build:
context: .
      dockerfile: WakeCommerce.API/Dockerfile
    container_name: wakecommerce-api
    ports:
      - "5000:8080"
      - "5001:8081"
    environment:
      - ASPNETCORE_ENVIRONMENT=Development
      - ASPNETCORE_URLS=http://+:8080
      - ConnectionStrings__DefaultConnection=Data Source=/app/data/wakecommerce.db
    volumes:
      - wakecommerce-data:/app/data
    restart: unless-stopped
    networks:
      - wakecommerce-network

volumes:
  wakecommerce-data:
    driver: local

networks:
  wakecommerce-network:
    driver: bridge
"@

Set-Content -Path "docker-compose.yml" -Value $dockerComposeContent -Encoding UTF8
Write-Host "docker-compose.yml criado com sucesso!" -ForegroundColor Green
