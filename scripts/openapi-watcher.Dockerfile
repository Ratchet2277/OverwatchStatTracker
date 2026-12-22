FROM ghcr.io/cirruslabs/flutter:stable

ARG OPENAPI_GENERATOR_VERSION=7.12.0
WORKDIR /workspace
RUN mkdir -p /opt/openapi-generator \
    && curl --fail --silent --show-error --location \
        "https://repo.maven.apache.org/maven2/org/openapitools/openapi-generator-cli/${OPENAPI_GENERATOR_VERSION}/openapi-generator-cli-${OPENAPI_GENERATOR_VERSION}.jar" \
        --output /opt/openapi-generator-cli.jar
COPY scripts/openapi-watch.sh /usr/local/bin/openapi-watch.sh
RUN chmod +x /usr/local/bin/openapi-watch.sh
ENTRYPOINT ["/usr/local/bin/openapi-watch.sh"]