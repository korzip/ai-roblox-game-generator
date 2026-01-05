#!/bin/bash

# Vibe Blocks MCP 서버 시작 스크립트

cd "$(dirname "$0")"
source ../venv/bin/activate

echo "Vibe Blocks MCP 서버 시작 중..."
echo "서버 주소: http://localhost:8000"
echo "SSE 엔드포인트: http://localhost:8000/sse"
echo ""
echo "종료하려면 Ctrl+C를 누르세요"

python main.py
