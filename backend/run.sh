#!/bin/bash

# Quick run script
# Usage: ./run.sh

echo "🚀 Starting AI Image Editor Backend..."
echo ""

# Activate virtual environment
if [ -d "venv" ]; then
    source venv/bin/activate
    echo "✅ Virtual environment activated"
else
    echo "❌ Virtual environment not found"
    echo "   Run ./setup.sh first"
    exit 1
fi

# Check if .env exists
if [ ! -f ".env" ]; then
    echo "❌ .env file not found"
    echo "   Run ./setup.sh first or create .env file"
    exit 1
fi

echo ""
echo "Starting server..."
echo "API will be available at: http://localhost:8000"
echo "Documentation: http://localhost:8000/docs"
echo ""
echo "Press Ctrl+C to stop"
echo ""

# Run the application
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

