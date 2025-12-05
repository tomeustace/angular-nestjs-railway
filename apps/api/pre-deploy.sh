#!/bin/bash
set -e

# Only run migrations if DATABASE_URL is set (server deployment)
if [ -n "$DATABASE_URL" ]; then
  echo '🔍 Pre-deploy debug info:'
  pwd
  echo ''
  echo '📂 Current directory contents:'
  ls -la
  echo ''
  echo '📂 apps/api contents:'
  ls -la apps/api/
  echo ''
  echo '📂 apps/api/prisma contents:'
  ls -la apps/api/prisma/
  echo ''
  echo '🗄️  Running migrations...'
  cd apps/api
  pnpm exec prisma migrate deploy --config=prisma.config.ts --schema=prisma/schema.prisma

  # Run seed only if SEED_DATABASE environment variable is set to true
  if [ "$SEED_DATABASE" = "true" ]; then
    echo ''
    echo '🌱 Seeding database...'
    pnpm exec ts-node prisma/seed.ts
    echo '✅ Database seeded successfully'
  else
    echo ''
    echo '⏭️  Skipping database seed (set SEED_DATABASE=true to enable)'
  fi
else
  echo '⏭️  Skipping migrations (DATABASE_URL not set - likely client service)'
fi



