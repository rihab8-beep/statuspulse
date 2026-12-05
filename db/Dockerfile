
FROM --platform=$BUILDPLATFORM golang:1.24.13-bookworm AS gosu-builder

ARG TARGETOS
ARG TARGETARCH

# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 --branch 1.19 https://github.com/tianon/gosu.git /src/gosu

WORKDIR /src/gosu

RUN go mod download \
    && CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
       go build -trimpath -ldflags="-s -w" -o /gosu . \
    && chmod 755 /gosu

FROM postgres:16

COPY --from=gosu-builder /gosu /usr/local/bin/gosu
COPY init.sql /docker-entrypoint-initdb.d/01-init.sql

RUN gosu --version && gosu postgres true

EXPOSE 5432
