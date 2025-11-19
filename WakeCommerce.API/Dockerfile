FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

COPY ["WakeCommerce.API/WakeCommerce.API.csproj", "WakeCommerce.API/"]
COPY ["WakeCommerce.Application/WakeCommerce.Application.csproj", "WakeCommerce.Application/"]
COPY ["WakeCommerce.Domain/WakeCommerce.Domain.csproj", "WakeCommerce.Domain/"]
COPY ["WakeCommerce.Infrastructure/WakeCommerce.Infrastructure.csproj", "WakeCommerce.Infrastructure/"]

RUN dotnet restore "WakeCommerce.API/WakeCommerce.API.csproj"

COPY . .

WORKDIR "/src/WakeCommerce.API"
RUN dotnet build "WakeCommerce.API.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "WakeCommerce.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app

RUN mkdir -p /app/data

EXPOSE 8080
EXPOSE 8081

COPY --from=publish /app/publish .

ENV ASPNETCORE_URLS=http://+:8080

ENTRYPOINT ["dotnet", "WakeCommerce.API.dll"]
