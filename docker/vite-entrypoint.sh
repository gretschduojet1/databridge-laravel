#!/bin/bash
set -e

# Install Node dependencies if not already done
if [ ! -f node_modules/.package-lock.json ] && [ ! -f node_modules/.yarn-integrity ]; then
    echo "Installing Node dependencies..."
    npm install
fi

exec npm run dev
