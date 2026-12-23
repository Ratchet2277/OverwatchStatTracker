FROM mcr.microsoft.com/dotnet/sdk:10.0 AS api-contract
WORKDIR /src
COPY . .
RUN dotnet restore OverwatchTracker.Api/OverwatchTracker.Api.csproj \
    && dotnet build OverwatchTracker.Api/OverwatchTracker.Api.csproj \
        --configuration Release \
        --no-restore
RUN dotnet OverwatchTracker.Api/bin/Release/net10.0/OverwatchTracker.Api.dll \
    export-openapi /tmp/openapi.json

FROM ghcr.io/cirruslabs/flutter:stable AS build
WORKDIR /src
COPY . .
COPY --from=api-contract /tmp/openapi.json /tmp/openapi.json
ARG OPENAPI_GENERATOR_VERSION=7.12.0
RUN curl --fail --silent --show-error --location \
        "https://repo.maven.apache.org/maven2/org/openapitools/openapi-generator-cli/${OPENAPI_GENERATOR_VERSION}/openapi-generator-cli-${OPENAPI_GENERATOR_VERSION}.jar" \
        --output /tmp/openapi-generator-cli.jar \
    && OPENAPI_GENERATOR_VERSION="$OPENAPI_GENERATOR_VERSION" \
        OPENAPI_SPEC_FILE=/tmp/openapi.json \
        OPENAPI_GENERATOR_JAR=/tmp/openapi-generator-cli.jar \
        bash scripts/generate-api-client.sh \
    && cd front \
    && flutter build web --release

FROM nginx:alpine AS runtime
COPY front/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/front/build/web /usr/share/nginx/html
COPY front/docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh
EXPOSE 80
ENTRYPOINT ["/docker-entrypoint.sh"]