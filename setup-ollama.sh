#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────
# Arya's Learning System — Ollama + Gemma Setup
# Run this on the MacBook Pro that hosts the agent.
# ──────────────────────────────────────────────────────────────
set -euo pipefail

echo "🦉 Arya's Learning System — Ollama + Gemma Setup"
echo "================================================="
echo ""

# 1. Check if Ollama is installed
if ! command -v ollama &>/dev/null; then
    echo "❌ Ollama not found."
    echo ""
    echo "Install Ollama from: https://ollama.com/download"
    echo "Or run: brew install ollama"
    echo ""
    read -p "Install via Homebrew now? [y/N] " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        brew install ollama
    else
        echo "Please install Ollama and re-run this script."
        exit 1
    fi
fi
echo "✅ Ollama found: $(ollama --version)"

# 2. Start Ollama service (if not running)
echo ""
echo "🚀 Ensuring Ollama is running..."
if ! curl -s http://localhost:11434/api/tags &>/dev/null; then
    echo "   Starting Ollama service..."
    ollama serve &>/dev/null &
    sleep 3
fi
echo "✅ Ollama is running at http://localhost:11434"

# 3. Pull Gemma 3 27B model
MODEL="gemma3:27b"
echo ""
echo "📦 Checking for model: ${MODEL}..."

if ollama list | grep -q "gemma3:27b"; then
    echo "✅ Model ${MODEL} is already available"
else
    echo "⬇️  Pulling ${MODEL}... (this may take a while)"
    ollama pull "${MODEL}"
    echo "✅ Model ${MODEL} pulled successfully"
fi

# 4. Quick test
echo ""
echo "🧪 Running a quick test..."
RESPONSE=$(ollama run "${MODEL}" "Say 'Hello Arya!' in exactly 3 words." 2>/dev/null || echo "FAILED")
echo "   Model response: ${RESPONSE}"

if [[ "${RESPONSE}" != "FAILED" ]]; then
    echo "✅ Model is working!"
else
    echo "⚠️  Model test failed. Check Ollama logs."
fi

# 5. Show summary
echo ""
echo "================================================="
echo "🎉 Ollama + Gemma setup complete!"
echo ""
echo "Configuration for agent/.env:"
echo "  OLLAMA_BASE_URL=http://localhost:11434"
echo "  OLLAMA_MODEL=${MODEL}"
echo ""
echo "Available models:"
ollama list
echo ""
echo "To test manually:"
echo "  ollama run ${MODEL} 'What is 2 + 2?'"
echo "================================================="
