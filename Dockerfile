# The build output is static files, so it is built once on the build machine's platform and
# copied into each architecture's nginx image.
FROM --platform=$BUILDPLATFORM node:26-alpine AS build
WORKDIR /src
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM nginxinc/nginx-unprivileged:1.31-alpine
# API_URL is the API's admin port on the stack's internal network; ADMIN_API_KEY is needed to load data.
ENV API_URL=http://api:8081
# Names, besides localhost and IP addresses, the dashboard answers to, separated by spaces (e.g.
# "nas.local happyx-admin.lan"). Any other Host is dropped (see nginx.conf.template).
ENV ADMIN_HOSTNAMES=""
COPY nginx.conf.template /etc/nginx/templates/default.conf.template
COPY --chmod=755 docker/05-check-admin-key.sh /docker-entrypoint.d/
COPY --from=build /src/dist /usr/share/nginx/html
EXPOSE 8080
