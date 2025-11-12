FROM node:20-bullseye AS builder
WORKDIR /app
COPY frontend/package.json frontend/package-lock.json* ./
COPY frontend/ ./
RUN npm ci --no-audit --no-fund
RUN npm run build

FROM nginx:stable-slim
COPY --from=builder /app/build /usr/share/nginx/html
COPY docker/nginx/frontend.conf /etc/nginx/conf.d/default.conf
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
