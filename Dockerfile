# ---------- STAGE 1: Builder ----------
FROM node:lts-alpine AS builder

# Arbeitsverzeichnis im Container
WORKDIR /app

# Nur Abhängigkeitsdateien kopieren (Cache besser nutzen)
COPY package*.json ./

# Saubere, reproduzierbare Installation
RUN npm ci

# Restlichen Code kopieren
COPY . .

# Vite Build
RUN npm run build


# ---------- STAGE 2: Runtime (Nginx) ----------
FROM nginx:alpine AS runtime

# Unsere Nginx-Config für SPA
COPY nginx/default.conf /etc/nginx/conf.d/default.conf

# Gebautes Frontend in das Nginx-Webroot
COPY --from=builder /app/dist /usr/share/nginx/html

# Port
EXPOSE 80

# Healthcheck (nutzt BusyBox wget in nginx:alpine)
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD wget -qO- http://localhost/healthz.html >/dev/null 2>&1 || exit 1

# (Optional) Nginx startet per default als PID 1 über ENTRYPOINT/CMD des Base-Images
