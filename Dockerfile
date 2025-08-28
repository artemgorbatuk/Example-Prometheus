# Образ asp.net для выполнения приложения
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS base
WORKDIR /app
EXPOSE 80
ENV ASPNETCORE_URLS=http://+:80

# Образ sdk для сборки
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
ARG BUILD_CONFIGURATION=Release
WORKDIR /src

# Копируем файлы проекта
COPY ["src/Example-Prometheus/Example-Prometheus.csproj", "Example-Prometheus/"]

# Восстанавливаем зависимости
RUN dotnet restore "Example-Prometheus/Example-Prometheus.csproj"

# Копируем исходный код в папку Example-Prometheus
COPY ["src/Example-Prometheus/", "Example-Prometheus/"]

# Сборка проекта
WORKDIR "/src/Example-Prometheus"
RUN dotnet build "Example-Prometheus.csproj" -c $BUILD_CONFIGURATION -o /app/build

# Публикация проекта
FROM build AS publish
ARG BUILD_CONFIGURATION=Release
RUN dotnet publish "Example-Prometheus.csproj" -c $BUILD_CONFIGURATION -o /app/publish /p:UseAppHost=false

# Копируем результат публикации
FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish/ .
ENTRYPOINT ["dotnet", "Example-Prometheus.dll"]