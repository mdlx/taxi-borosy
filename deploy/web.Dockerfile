# Contexte de construction : la racine du dépôt.
FROM node:22-alpine AS build
WORKDIR /app
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY frontend/ ./
ENV VITE_API_URL=/api/v1
# À passer à true en même temps que OUVERT_AU_PUBLIC dans docker-compose.yml.
ENV VITE_OUVERT_AU_PUBLIC=false
RUN npm run build

FROM nginx:alpine
COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
