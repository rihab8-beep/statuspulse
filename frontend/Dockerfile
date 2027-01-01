FROM nginxinc/nginx-unprivileged:1.27.3-alpine

LABEL org.opencontainers.image.title="statuspulse-ui"
LABEL org.opencontainers.image.description="StatusPulse frontend"
LABEL org.opencontainers.image.version="1.0.0"

# Switch to root temporarily to update system packages
USER root

# Update Alpine package indexes and upgrade installed packages
RUN apk update && \
    apk upgrade --no-cache

# Copy Nginx configuration
COPY nginx/default.conf /etc/nginx/conf.d/default.conf

# Copy entrypoint script
COPY --chmod=755 docker-entrypoint.d/40-config.sh \
    /docker-entrypoint.d/40-config.sh

# Copy frontend files
COPY src/ /usr/share/nginx/html/

# API configuration
ENV API_URL=http://localhost:8000

# Return to non-root user
USER 101

EXPOSE 8080

# Container health check
HEALTHCHECK --interval=10s --timeout=5s --retries=5 \
    CMD ["sh", "-c", "wget -qO- http://localhost:8080/ || exit 1"]

