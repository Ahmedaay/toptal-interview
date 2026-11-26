FROM oven/bun:1.3-alpine AS build

WORKDIR /src

COPY package.json bun.lock ./
RUN bun install --frozen-lockfile --ignore-scripts

COPY . .
RUN bun run build

FROM nginxinc/nginx-unprivileged:1.29-alpine AS runtime

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/dist/angular-conduit/browser /usr/share/nginx/html

EXPOSE 8080
