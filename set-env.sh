#!/bin/bash

# ForkCast Environment Variables Setup
# Run this script before building in Xcode or use these in your CI/CD

# Load from .env file if it exists
if [ -f .env ]; then
    export $(cat .env | grep -v '^#' | xargs)
    echo "✅ Environment variables loaded from .env"
else
    echo "⚠️  No .env file found. Please create one from .env.example"
    exit 1
fi

# For Xcode builds, you can also set these in your scheme:
# 1. Edit Scheme -> Run -> Arguments -> Environment Variables
# 2. Add SUPABASE_URL, SUPABASE_ANON_KEY, and GROQ_API_KEY

echo "Environment variables set:"
echo "  SUPABASE_URL: ${SUPABASE_URL:0:30}..."
echo "  SUPABASE_ANON_KEY: ${SUPABASE_ANON_KEY:0:20}..."
echo "  GROQ_API_KEY: ${GROQ_API_KEY:0:15}..."