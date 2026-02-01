#!/bin/bash

echo "========================================"
echo "  NIRA System Server - Starting..."
echo "========================================"
echo ""

# Check if node_modules exists
if [ ! -d "node_modules" ]; then
    echo "Installing dependencies..."
    npm install
    echo ""
fi

# Check if .env exists
if [ ! -f ".env" ]; then
    echo "Creating .env file from .env.example..."
    cp .env.example .env
    echo ""
fi

# Get IP address
echo "Finding your IP address..."
node get-ip.js
echo ""

# Start server
echo "Starting server..."
echo ""
node server.js
