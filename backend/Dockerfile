FROM node:22-alpine AS build

WORKDIR /src

RUN apk add --no-cache openssl

COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY . .
RUN npx prisma generate && npx nx build api --configuration=production

FROM node:22-alpine AS runtime

ENV NODE_ENV=production \
    HOST=0.0.0.0 \
    PORT=3000

WORKDIR /app

RUN apk add --no-cache openssl tini \
 && addgroup -S api && adduser -S -G api api

COPY --from=build /src/dist/api/package.json /src/dist/api/package-lock.json ./
RUN npm ci --omit=dev --no-audit --no-fund \
 && npm install --no-save --no-audit --no-fund prisma@4.16.2 \
 && npm cache clean --force

COPY --from=build /src/src/prisma ./prisma
RUN npx prisma generate --schema prisma/schema.prisma

COPY --from=build /src/dist/api ./
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod +x /usr/local/bin/docker-entrypoint.sh && chown -R api:api /app

USER api

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD wget -qO- http://127.0.0.1:3000/api/health || exit 1

ENTRYPOINT ["/sbin/tini", "--", "docker-entrypoint.sh"]
CMD ["node", "main.js"]
