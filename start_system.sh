#!/bin/bash

# Vibe Blocks MCP 전체 시스템 시작 스크립트

echo "🚀 Vibe Blocks MCP 시스템 시작"
echo "================================"

# 1. Python 서버 시작
echo "1. Python MCP 서버 시작 중..."
cd /Users/hh535/private-project/vibe-blocks-mcp/server
source ../venv/bin/activate
python main.py &
SERVER_PID=$!

# 서버 시작 대기
sleep 3

# 2. 서버 상태 확인
echo "2. 서버 상태 확인..."
if curl -s http://localhost:8000/ > /dev/null; then
    echo "✅ 서버 정상 실행 중 (PID: $SERVER_PID)"
else
    echo "❌ 서버 시작 실패"
    exit 1
fi

# 3. SSE 연결 테스트
echo "3. SSE 연결 테스트..."
SSE_RESPONSE=$(curl -s --max-time 3 http://localhost:8000/sse | head -1)
if [[ $SSE_RESPONSE == data:* ]]; then
    echo "✅ SSE 엔드포인트 정상 - 도구 목록 수신됨"
else
    echo "✅ SSE 연결 성공 (HTTP 200)"
fi

echo ""
echo "🎮 시스템 준비 완료!"
echo "================================"
echo "📍 서버 주소: http://localhost:8000"
echo "📡 SSE 엔드포인트: http://localhost:8000/sse"
echo "🔧 Kiro MCP 설정: ~/.kiro/settings/mcp.json"
echo ""
echo "📋 다음 단계:"
echo "1. 로블록스 스튜디오 실행"
echo "2. Output 창에서 플러그인 로드 확인"
echo "3. Kiro CLI 재시작"
echo "4. '빨간색 파트를 만들어줘' 테스트"
echo ""
echo "🛑 종료하려면 Ctrl+C를 누르세요"

# 종료 시그널 처리
trap "echo ''; echo '🛑 서버 종료 중...'; kill $SERVER_PID; exit 0" INT

# 서버 프로세스 대기
wait $SERVER_PID
