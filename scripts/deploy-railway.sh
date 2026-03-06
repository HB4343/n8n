#!/bin/bash
# Quick Railway Deployment Script

set -e

echo "🚀 n8n Railway Deployment Setup"
echo "================================="

# Check if Railway CLI is installed
if ! command -v railway &> /dev/null; then
    echo "❌ Railway CLI not found. Installing..."
    npm install -g @railway/cli
fi

# Login
echo ""
echo "📝 Step 1: Login to Railway"
railway login

# Create project
echo ""
echo "🆕 Step 2: Create new project"
echo "Enter project name (e.g., n8n-prod):"
read PROJECT_NAME
railway init --name "$PROJECT_NAME"

# Add PostgreSQL
echo ""
echo "🗄️  Step 3: Adding PostgreSQL database"
railway add postgresql

# Generate encryption key
ENCRYPTION_KEY=$(openssl rand -hex 32)

# Set environment variables
echo ""
echo "🔐 Step 4: Setting environment variables"
echo "Enter admin username (default: admin):"
read ADMIN_USER
ADMIN_USER=${ADMIN_USER:-admin}

echo "Enter admin password (will be hidden):"
read -s ADMIN_PASSWORD

railway variables set N8N_ENCRYPTION_KEY="$ENCRYPTION_KEY"
railway variables set N8N_BASIC_AUTH_ACTIVE=true
railway variables set N8N_BASIC_AUTH_USER="$ADMIN_USER"
railway variables set N8N_BASIC_AUTH_PASSWORD="$ADMIN_PASSWORD"
railway variables set NODE_ENV=production
railway variables set N8N_PROTOCOL=https

# Get domain
echo ""
echo "🌐 Step 5: Generating domain"
DOMAIN=$(railway domain | grep "Domain:" | awk '{print $2}')

if [ -z "$DOMAIN" ]; then
    echo "⚠️  No domain generated yet. Will be available after first deployment."
    echo "You'll need to set these manually after deploy:"
    echo "  railway variables set WEBHOOK_URL=https://\$RAILWAY_PUBLIC_DOMAIN"
    echo "  railway variables set N8N_HOST=\$RAILWAY_PUBLIC_DOMAIN"
else
    railway variables set WEBHOOK_URL="https://$DOMAIN"
    railway variables set N8N_HOST="$DOMAIN"
    echo "✅ Domain configured: https://$DOMAIN"
fi

# Build
echo ""
echo "🔨 Step 6: Building n8n"
pnpm build

# Deploy
echo ""
echo "🚀 Step 7: Deploying to Railway"
railway up

echo ""
echo "✅ Deployment complete!"
echo ""
echo "📋 Summary:"
echo "  Project: $PROJECT_NAME"
echo "  URL: https://$DOMAIN (if available)"
echo "  Admin User: $ADMIN_USER"
echo ""
echo "🔍 View logs: railway logs"
echo "🌐 Open dashboard: railway open"
echo ""
echo "⚠️  If domain wasn't set, run these commands after first deploy:"
echo "  railway variables set WEBHOOK_URL=https://\$RAILWAY_PUBLIC_DOMAIN"
echo "  railway variables set N8N_HOST=\$RAILWAY_PUBLIC_DOMAIN"
echo "  railway redeploy"
