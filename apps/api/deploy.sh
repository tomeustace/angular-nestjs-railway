#!/bin/bash
set -e

# Get the directory where this script is located (apps/api)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Get the project root (parent of apps/)
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
# Dist directory for the built API
DIST_DIR="$PROJECT_ROOT/dist/apps/api"
# Dist directory for the built client
CLIENT_DIST_DIR="$PROJECT_ROOT/dist/apps/angular-nestjs-railway-template/browser"

# Detect if this is a client build (client dist exists but API dist doesn't, or DATABASE_URL is not set)
if [ -z "$DATABASE_URL" ] || ([ -d "$CLIENT_DIST_DIR" ] && [ ! -d "$DIST_DIR" ]); then
  echo "⏭️  Detected client build - skipping API deployment"
  echo "   If this is a server deployment, ensure DATABASE_URL is set and API build completed"
  exit 0
fi

echo "🚀 Starting Railway deployment process..."
echo "📁 Working from: $SCRIPT_DIR"
echo "📦 Dist directory: $DIST_DIR"

# Verify schema file exists
if [ ! -f "$SCRIPT_DIR/prisma/schema.prisma" ]; then
  echo "❌ Error: Schema file not found at $SCRIPT_DIR/prisma/schema.prisma"
  exit 1
fi

# Verify dist directory exists
if [ ! -d "$DIST_DIR" ]; then
  echo "❌ Error: Dist directory not found at $DIST_DIR"
  echo "   Make sure the build has completed successfully"
  exit 1
fi

echo "📦 Generating Prisma Client..."
# Run from project root - pnpm exec may resolve paths from workspace root
cd "$PROJECT_ROOT"
echo "📦 PROJECT_ROOT: $PROJECT_ROOT"

# Use pnpm exec to ensure proper dependency resolution in monorepo
# Use paths relative to project root (same pattern as pre-deploy.sh)
pnpm exec prisma generate --config=apps/api/prisma.config.ts --schema=apps/api/prisma/schema.prisma

# Verify Prisma client was generated (at workspace root)
PRISMA_CLIENT_SRC="$PROJECT_ROOT/node_modules/.prisma/client"

# Verify Prisma client was generated
if [ ! -d "$PRISMA_CLIENT_SRC" ]; then
  echo "❌ Error: Prisma client not found at $PRISMA_CLIENT_SRC"
  echo "   Checking if .prisma directory exists..."
  if [ -d "$PROJECT_ROOT/node_modules/.prisma" ]; then
    ls -la "$PROJECT_ROOT/node_modules/.prisma"
  else
    echo "   .prisma directory doesn't exist"
    echo "   Checking node_modules structure..."
    ls -la "$PROJECT_ROOT/node_modules" 2>/dev/null | head -10 || echo "   node_modules not accessible"
  fi
  exit 1
fi
echo "✅ Prisma client generated successfully at $PRISMA_CLIENT_SRC"

echo "📋 Copying Prisma Client to dist folder..."
# Create node_modules/.prisma directory in dist if it doesn't exist
mkdir -p "$DIST_DIR/node_modules/.prisma"
# Copy the generated Prisma client to dist (only if not already there or if source is newer)
if [ ! -d "$DIST_DIR/node_modules/.prisma/client" ] || [ "$PRISMA_CLIENT_SRC" -nt "$DIST_DIR/node_modules/.prisma/client" ]; then
  cp -r "$PRISMA_CLIENT_SRC" "$DIST_DIR/node_modules/.prisma/client"
  echo "✅ Prisma client copied to $DIST_DIR/node_modules/.prisma/client"
else
  echo "ℹ️  Prisma client already exists in dist, skipping copy"
fi

echo "📥 Installing dependencies in dist folder..."
# Install dependencies in dist folder (this will install @prisma/client-runtime-utils)
# The webpack build generates a package.json with all required dependencies
cd "$DIST_DIR"
# Use npm for better compatibility in dist folder (pnpm requires workspace structure)
npm install --production --no-audit --no-fund
echo "✅ Dependencies installed"

echo "✅ Starting NestJS application..."
echo "ℹ️  Note: Database migrations should be handled by Railway's preDeployCommand"
cd "$PROJECT_ROOT"
node dist/apps/api/main.js



