#!/bin/bash
# Development startup script for Codespaces

set -e

echo "🚀 Starting n8n Development Environment"
echo "======================================="

# Check if build is needed
if [ ! -d "packages/cli/dist" ]; then
    echo "📦 First run detected. Building n8n..."
    pnpm build
fi

# Check PostgreSQL
echo ""
echo "🗄️  Checking PostgreSQL..."
until pg_isready -h postgres -U postgres > /dev/null 2>&1; do
    echo "Waiting for PostgreSQL..."
    sleep 2
done
echo "✅ PostgreSQL ready"

# Set development environment variables
export N8N_ENCRYPTION_KEY=${N8N_ENCRYPTION_KEY:-$(openssl rand -hex 32)}
export DB_TYPE=postgresdb
export DB_POSTGRESDB_HOST=postgres
export DB_POSTGRESDB_PORT=5432
export DB_POSTGRESDB_DATABASE=n8n
export DB_POSTGRESDB_USER=postgres
export DB_POSTGRESDB_PASSWORD=password
export N8N_DIAGNOSTICS_ENABLED=false
export N8N_PERSONALIZATION_ENABLED=false

# Start n8n
echo ""
echo "🎉 Starting n8n on http://localhost:5678"
echo "Press Ctrl+C to stop"
echo ""

pnpm start
