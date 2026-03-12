#!/bin/bash

# 통신 테스트 스크립트

echo "=== Vibe Blocks MCP 통신 테스트 ==="
echo ""

echo "1. 서버 상태 확인..."
curl -s http://localhost:8000/ | jq .
echo ""

echo "2. 빨간 파트 생성 명령 전송..."
curl -s -X POST http://localhost:8000/execute_tool \
  -H "Content-Type: application/json" \
  -d '{"name": "create_instance", "arguments": {"className": "Part", "name": "RedPart", "properties": {"Size": [4, 1, 2], "Position": [0, 5, 0], "Color": [255, 0, 0]}}}' | jq .
echo ""

echo "3. 플러그인이 가져갈 명령 확인..."
curl -s -X POST http://localhost:8000/plugin_command | jq .
echo ""

echo "4. 파란 파트 생성 명령 전송..."
curl -s -X POST http://localhost:8000/execute_tool \
  -H "Content-Type: application/json" \
  -d '{"name": "create_instance", "arguments": {"className": "Part", "name": "BluePart", "properties": {"Size": [2, 2, 2], "Position": [5, 3, 0], "Color": [0, 0, 255]}}}' | jq .
echo ""

echo "5. Luau 코드 실행 명령 전송..."
curl -s -X POST http://localhost:8000/execute_tool \
  -H "Content-Type: application/json" \
  -d '{"name": "execute_luau", "arguments": {"script": "print(\"Hello from Vibe Blocks MCP!\")"}}' | jq .
echo ""

echo "=== 테스트 완료 ==="
echo "로블록스 스튜디오에서 Output 창을 확인하세요!"
