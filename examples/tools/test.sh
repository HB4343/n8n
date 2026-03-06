#!/bin/bash
# Example tool: Test runner

set -e

echo "🧪 Running tests..."

TEST_SUITE=${1:-all}
echo "Test suite: $TEST_SUITE"

# Your test logic here
# npm test
# pytest
# etc.

echo "✅ Tests passed!"
