# 🎮 AI로 로블록스 게임을 자동으로 만들어보자!

"빨간색 파트를 만들어줘"라고 말하면 로블록스 스튜디오에서 자동으로 게임이 만들어진다면 어떨까요?

이 프로젝트는 **AI와 로블록스를 연결해서 평문으로 게임을 자동 생성하는 시스템**입니다!

## ✨ 완성하면 이런 게 가능해요

```
당신: "빨간색 점프 플랫폼 5개를 계단식으로 만들어줘"
AI: 네! 로블록스에서 만들어드릴게요.
→ 로블록스 스튜디오에 자동으로 게임 오브젝트 생성! ✨
```

## 🚀 5분만에 시작하기

### 방법 1: GitHub에서 다운로드 (추천! ⭐)

```bash
# 1. 프로젝트 다운로드
git clone https://github.com/korzip/ai-roblox-game-generator.git
cd ai-roblox-game-generator

# 2. Python 환경 설정
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# 3. 로블록스 플러그인 설치
cp roblox_plugin/init.lua ~/Documents/Roblox/Plugins/RobloxAIGame.lua

# 4. 시스템 시작
./start_system.sh
```

### 방법 2: 직접 만들기

<details>
<summary>📝 단계별 가이드 (클릭해서 펼치기)</summary>

#### 1단계: 프로젝트 폴더 만들기
```bash
mkdir ~/roblox-ai-game
cd ~/roblox-ai-game
python3 -m venv venv
source venv/bin/activate
pip install fastapi uvicorn sse-starlette pydantic
```

#### 2단계: 파일 만들기

**VS Code 사용자 (추천):**
```bash
code .  # VS Code로 폴더 열기
```

**터미널 사용자:**
```bash
mkdir server roblox_plugin
nano server/main.py  # 또는 vim, gedit 등
```

**Windows 사용자:**
- 메모장으로 파일 만들고 확장자를 `.py`로 저장

#### 3단계: 코드 복사하기
GitHub 저장소에서 파일들을 복사해서 붙여넣으세요:
- `server/main.py`
- `roblox_plugin/init.lua`
- 기타 설정 파일들

</details>

## 🎮 사용 방법

### 1. 로블록스 스튜디오 실행
- 새 프로젝트 생성
- Output 창 열기 (View → Output)
- "🎮 로블록스 AI 게임 플러그인이 준비되었습니다!" 메시지 확인

### 2. AI 채팅 시작
```bash
kiro-cli chat
```

### 3. 게임 만들어보기
```
"빨간색 파트를 만들어줘"
"점프 게임을 만들어줘"
"초록색 플랫폼 3개를 계단식으로 만들어줘"
"장애물 코스를 만들어줘"
```

## 🛠️ 필요한 것들

- **Python 3.9+**: [다운로드](https://www.python.org/downloads/)
- **Roblox Studio**: [다운로드](https://www.roblox.com/create)
- **Kiro CLI**: [설치 가이드](https://cli.kiro.dev/install)

## 🐛 문제 해결

### ❌ "GitHub에서 다운로드할 수 없어요"
```bash
# ZIP 파일로 다운로드
# GitHub 페이지에서 "Code" → "Download ZIP" 클릭
```

### ❌ "서버에 연결할 수 없습니다"
```bash
# 서버 상태 확인
curl http://localhost:8000
# 서버 재시작
./start_system.sh
```

### ❌ "플러그인이 로드되지 않습니다"
- 로블록스 스튜디오 완전 종료 후 재시작
- 플러그인 파일 위치 확인: `~/Documents/Roblox/Plugins/RobloxAIGame.lua`

## 🚀 더 발전시켜보기

이 기본 시스템으로 이런 것들을 만들 수 있어요:

- **복잡한 게임 구조**: 성, 미로, 레이싱 트랙
- **인터랙티브 요소**: 버튼, 텔레포트, 애니메이션
- **게임 로직**: 점수 시스템, 타이머, 승리 조건

## 📚 더 알아보기

- **📖 상세 튜토리얼**: [블로그 포스트 링크]
- **🔧 고급 기능**: [원본 프로젝트](https://blog.pages.kr/3509)
- **💬 질문하기**: [GitHub Issues](https://github.com/korzip/ai-roblox-game-generator/issues)
- **⭐ GitHub 저장소**: https://github.com/korzip/ai-roblox-game-generator

## 🏷️ 태그
`#로블록스` `#AI` `#게임개발` `#Python` `#자동화` `#MCP` `#튜토리얼`

---

**⭐ 이 프로젝트가 도움이 되었다면 GitHub 스타를 눌러주세요!**

**🎮 즐거운 게임 개발 되세요!** ✨
