FROM eclipse-temurin:25-jre-jammy

ARG MINECRAFT_VERSION=26.4.1
ARG SERVER_JAR_URL=https://piston-data.mojang.com/v1/objects/20079a472e74225dc17f924ae69eb7710b372f58/server.jar
ARG SERVER_JAR_SHA1=20079a472e74225dc17f924ae69eb7710b372f58

LABEL org.opencontainers.image.version="${MINECRAFT_VERSION}"

WORKDIR /opt/minecraft

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && curl --fail --location --silent --show-error "${SERVER_JAR_URL}" --output server.jar \
    && echo "${SERVER_JAR_SHA1}  server.jar" | sha1sum --check --status \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /data

COPY entrypoint.sh /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/bin/sh", "/usr/local/bin/entrypoint.sh"]
