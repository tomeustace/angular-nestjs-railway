#!/bin/bash
set -e

echo "🏗️  Building Angular application for Railway..."

# Replace API_URL placeholder in source file before building if API_URL is set
if [ -n "$API_URL" ]; then
  echo "🔧 Setting API URL to: $API_URL"
  # Replace the placeholder in the environment.prod.ts file
  sed -i "s|API_URL_PLACEHOLDER|$API_URL|g" apps/angular-nestjs-railway-template/src/environments/environment.prod.ts
  echo "✅ API URL configured in environment file"
else
  echo "⚠️  WARNING: API_URL environment variable not set!"
  echo "   The build will proceed, but API calls may fail."
  echo "   Set API_URL in Railway to your backend URL (e.g., https://your-api.railway.app/api)"
  echo "   Continuing with placeholder..."
fi

# Build the Angular app
echo "📦 Building Angular application..."
pnpm client:build

echo "✅ Build complete!"



