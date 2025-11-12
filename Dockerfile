# Stage 0: Build frontend
FROM node:20-bullseye as frontend-build
WORKDIR /app/frontend
COPY frontend/package.json frontend/package-lock.json* ./
COPY frontend/ ./
# install and build (adjust if you use pnpm/yarn)
RUN npm ci --no-audit --no-fund
# Use SvelteKit adapter-static or adapter-node; here we assume static build
RUN npm run build

# Stage 1: final image with Python and services
FROM python:3.11-slim

ENV DEBIAN_FRONTEND=noninteractive
# Install system packages: nginx, mosquitto, dnsmasq, supervisor, build deps
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    nginx \
    mosquitto \
    dnsmasq \
    supervisor \
    curl \
    ca-certificates \
    gcc \
    libpq-dev \
    # cleanup
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

# Create app dirs
WORKDIR /opt/app
# Copy backend code
COPY backend/ /opt/app/backend/
# Copy requirements and install
COPY backend/requirements.txt /opt/app/backend/requirements.txt
RUN pip install --no-cache-dir -r /opt/app/backend/requirements.txt

# Copy built frontend static files from frontend-build
COPY --from=frontend-build /app/frontend/build /var/www/svelte

# Copy config files
COPY docker/nginx/nginx.conf /etc/nginx/nginx.conf
COPY docker/mosquitto/mosquitto.conf /etc/mosquitto/mosquitto.conf
COPY docker/dnsmasq/dnsmasq.conf /etc/dnsmasq.conf
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# expose http and mqtt ports if you want to map outside container
EXPOSE 80 1883

# healthcheck (optional)
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s \
  CMD curl -f http://127.0.0.1/ || exit 1

# run supervisor that manages nginx, mosquitto, dnsmasq, and uvicorn
CMD ["/usr/bin/supervisord","-n","-c","/etc/supervisor/conf.d/supervisord.conf"]
