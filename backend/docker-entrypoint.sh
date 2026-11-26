#!/bin/sh
set -e

if [ -z "$DATABASE_URL" ] && [ -n "$DB_HOST" ]; then
  DB_USER_ENC=$(node -e 'process.stdout.write(encodeURIComponent(process.env.DB_USERNAME))')
  DB_PASS_ENC=$(node -e 'process.stdout.write(encodeURIComponent(process.env.DB_PASSWORD))')
  DATABASE_URL="postgresql://${DB_USER_ENC}:${DB_PASS_ENC}@${DB_HOST}:${DB_PORT:-5432}/${DB_NAME:-conduit}?schema=public"
  if [ -n "$DB_SSLMODE" ]; then
    DATABASE_URL="${DATABASE_URL}&sslmode=${DB_SSLMODE}"
  fi
  export DATABASE_URL
fi

if [ "$RUN_MIGRATIONS" = "true" ]; then
  npx prisma migrate deploy --schema prisma/schema.prisma
fi

exec "$@"
