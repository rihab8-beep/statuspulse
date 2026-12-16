FROM nginxinc/nginx-unprivileged:alpine
# Correctif CVE-2026-111497 (brotli-libs) : à retirer quand l'image de base sera à jour
USER root
RUN apk upgrade --no-cache brotli-libs

USER 101

COPY src/ /usr/share/nginx/html/

EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=5s --retries=5 \
    CMD ["sh", "-c", "wget -qO- http://localhost:8080/ || exit 1"]
