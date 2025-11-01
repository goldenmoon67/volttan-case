#!/bin/bash

# AI Image Editor Backend - Quick Setup Script
# Usage: ./setup.sh

set -e

echo "🚀 AI Image Editor Backend - Quick Setup"
echo "=========================================="
echo ""

# Check Python version
echo "📋 Checking Python version..."
python3 --version

# Create virtual environment
echo ""
echo "🔧 Creating virtual environment..."
if [ -d "venv" ]; then
    echo "   Virtual environment already exists, skipping..."
else
    python3 -m venv venv
    echo "   ✅ Virtual environment created"
fi

# Activate virtual environment
echo ""
echo "🔌 Activating virtual environment..."
source venv/bin/activate

# Upgrade pip
echo ""
echo "📦 Upgrading pip..."
pip install --upgrade pip

# Install dependencies
echo ""
echo "📚 Installing dependencies..."
pip install -r requirements.txt

# Check if .env exists
echo ""
if [ -f ".env" ]; then
    echo "✅ .env file exists"
else
    echo "⚠️  .env file not found"
    echo "   Creating from .env.example..."
    
    if [ -f ".env.example" ]; then
        cp .env.example .env
        echo "   ✅ .env file created"
        echo ""
        echo "⚠️  IMPORTANT: Edit .env file and add your FAL_API_KEY"
        echo "   The API key has been provided in the assignment"
    else
        echo "   ❌ .env.example not found"
        echo "   Please create .env file manually with FAL_API_KEY"
    fi
fi

# Create uploads directory
echo ""
echo "📁 Creating uploads directory..."
mkdir -p uploads
echo "   ✅ Uploads directory ready"

# Initialize database
echo ""
echo "🗄️  Database will be initialized on first run"

echo ""
echo "=========================================="
echo "✅ Setup complete!"
echo "=========================================="
echo ""
echo "To start the server:"
echo "  1. Make sure .env file has your FAL_API_KEY"
echo "  2. Run: source venv/bin/activate"
echo "  3. Run: uvicorn app.main:app --reload"
echo ""
echo "Or simply run: ./run.sh"
echo ""
echo "API will be available at:"
echo "  • Local: http://localhost:8000"
echo "  • Docs: http://localhost:8000/docs"
echo "  • Health: http://localhost:8000/api/health"
echo ""
echo "To test the API:"
echo "  python test_api.py --image your_image.jpg --prompt 'your prompt'"
echo ""

