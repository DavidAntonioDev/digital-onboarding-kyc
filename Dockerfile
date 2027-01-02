# One container for the website and the API (D12).

# Stage 1: build the Angular page.
FROM node:24-slim AS web
WORKDIR /web
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci
COPY frontend/ ./
RUN npm run build

# Stage 2: compile the API.
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS api
WORKDIR /src
COPY backend/Kyc.Core/Kyc.Core.csproj Kyc.Core/
COPY backend/Kyc.Api/Kyc.Api.csproj Kyc.Api/
RUN dotnet restore Kyc.Api/Kyc.Api.csproj
COPY backend/Kyc.Core/ Kyc.Core/
COPY backend/Kyc.Api/ Kyc.Api/
RUN dotnet publish Kyc.Api/Kyc.Api.csproj -c Release -o /app --no-restore

# Stage 3: the final image, with only the .NET runtime and the results.
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
COPY --from=api /app ./
COPY --from=web /web/dist/frontend/browser ./wwwroot/
# User without root permissions that the official image already includes.
USER $APP_UID
ENTRYPOINT ["dotnet", "Kyc.Api.dll"]
