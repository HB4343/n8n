#!/bin/bash
# Example tool: Deploy script

set -e

echo "🚀 Starting deployment..."

TARGET=${1:-staging}
echo "Target: $TARGET"

# Your deploy logic here
# railway deploy --environment $TARGET
# kubectl apply -f k8s/
# etc.

echo "✅ Deployment complete!"
echo "URL: https://$TARGET.example.com"
