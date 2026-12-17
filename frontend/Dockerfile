FROM node:22-alpine AS build
WORKDIR /app
COPY package.json ./
RUN npm install --no-audit --no-fund
COPY . .
ARG APP_VERSION=1.0.0
ENV VITE_APP_VERSION=$APP_VERSION
RUN npm run build

FROM nginx:1.28-alpine
ENV BACKEND_HOST=backend
ENV NGINX_ENVSUBST_FILTER=^BACKEND_HOST$
COPY nginx.conf /etc/nginx/templates/default.conf.template
COPY --from=build /app/dist/ /usr/share/nginx/html/
EXPOSE 80
