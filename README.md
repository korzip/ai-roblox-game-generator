# 🎮 Vibe Blocks MCP

AI에게 말하면 로블록스 스튜디오에서 자동으로 게임이 만들어지는 시스템입니다.

## ✨ 데모

```
당신: "빨간색 점프 플랫폼 5개를 계단식으로 만들어줘"
AI: 네! 로블록스에서 만들어드릴게요.
→ 로블록스 스튜디오에 자동으로 게임 오브젝트 생성! ✨
```

## 🚀 빠른 시작

### 1) Python 환경 설정
```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### 2) 로블록스 플러그인 설치
```bash
# Mac/Linux
cp roblox_plugin/init.lua ~/Documents/Roblox/Plugins/RobloxAIGame.lua

# Windows
copy roblox_plugin\init.lua "%USERPROFILE%\Documents\Roblox\Plugins\RobloxAIGame.lua"
```

### 3) 서버 실행
```bash
./start_system.sh
```

### 4) Kiro MCP 설정 (URL 방식)
`~/.kiro/settings/mcp.json`에 서버 URL을 등록합니다.
```json
{
  "mcpServers": {
    "vibe-blocks": {
      "url": "http://localhost:8000/sse"
    }
  }
}
```

> 참고: `cli.json`은 현재 사용하지 않습니다. 필요하면 다시 활성화하세요.

### 5) Kiro 실행
```bash
kiro-cli chat
```

## 🔌 MCP 엔드포인트

- `GET /sse`  : SSE 스트림 (MCP 핸드셰이크 및 메시지 수신)
- `POST /sse` : Streamable HTTP JSON-RPC 처리
- `POST /messages` : JSON-RPC 요청 수신

## 📁 프로젝트 구조

```
vibe-blocks-mcp/
├── server/
│   ├── main.py              # FastAPI MCP 서버 (SSE + HTTP)
│   ├── mcp_stdio.py         # MCP stdio 서버 (옵션)
│   ├── requirements.txt
│   └── start_server.sh
├── roblox_plugin/
│   ├── init.lua
│   └── default.project.json
├── examples/
│   └── prompts.md
├── start_system.sh
├── test_communication.sh
└── README.md
```

## 🎮 사용 예시

- "빨간색 파트를 만들어줘"
- "점프 게임을 만들어줘"
- "초록색 플랫폼 3개를 계단식으로 만들어줘"
- "장애물 코스를 만들어줘"

## 🛠️ 필요한 것들

- Python 3.9+
- Roblox Studio
- Kiro CLI

## 🐛 문제 해결

### 서버 연결 실패
```bash
lsof -i :8000
./start_system.sh
```

### 플러그인 로드 실패
- 로블록스 스튜디오 재시작
- Output 창에서 "🎮 로블록스 AI 게임 플러그인이 준비되었습니다!" 메시지 확인

## 📄 라이선스

MIT License
