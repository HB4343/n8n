#!/bin/bash
# Example tool: Build script

set -e

echo "🔨 Starting build..."

ENV=${1:-development}
echo "Environment: $ENV"

# Your build logic here
# npm run build
# docker build -t myapp:$ENV .
# etc.

echo "✅ Build complete!"
echo "Timestamp: $(date)"
