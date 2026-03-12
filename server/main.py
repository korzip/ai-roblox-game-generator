from fastapi import FastAPI, Request, Body
from fastapi.responses import JSONResponse
from sse_starlette.sse import EventSourceResponse
import json
import asyncio
from typing import Dict, Any, Optional, Set
from pydantic import BaseModel

app = FastAPI(title="Vibe Blocks MCP Server")

class ToolRequest(BaseModel):
    name: str
    arguments: Dict[str, Any] = {}

# MCP 도구 정의
MCP_TOOLS = [
    {
        "name": "create_roblox_part",
        "description": "Create a new part in Roblox Studio",
        "inputSchema": {
            "type": "object",
            "properties": {
                "name": {"type": "string", "description": "Part name"},
                "size": {"type": "array", "items": {"type": "number"}, "description": "Size as [x, y, z]"},
                "position": {"type": "array", "items": {"type": "number"}, "description": "Position as [x, y, z]"},
                "color": {"type": "array", "items": {"type": "integer"}, "description": "RGB color as [r, g, b]"}
            },
            "required": ["name"]
        }
    },
    {
        "name": "create_roblox_game",
        "description": "Create a complete game based on description",
        "inputSchema": {
            "type": "object",
            "properties": {
                "description": {"type": "string", "description": "Game description in Korean"},
                "type": {"type": "string", "enum": ["jump", "racing", "adventure", "puzzle"], "description": "Game type"}
            },
            "required": ["description"]
        }
    }
]

# 명령 큐
command_queue = []
_sse_clients: Set[asyncio.Queue] = set()
_mcp_sse_clients: Set[asyncio.Queue] = set()

@app.get("/")
async def root():
    return {"message": "Vibe Blocks MCP Server", "status": "running", "tools": len(MCP_TOOLS)}

def _oauth_metadata(request: Request) -> Dict[str, Any]:
    base_url = f"{request.url.scheme}://{request.url.netloc}"
    return {
        "issuer": base_url,
        "authorization_endpoint": "",
        "token_endpoint": "",
        "response_types_supported": [],
        "grant_types_supported": [],
    }

@app.get("/.well-known/oauth-authorization-server")
@app.get("/.well-known/oauth-authorization-server/mcp/sse")
@app.get("/mcp/sse/.well-known/oauth-authorization-server")
async def oauth_server_metadata(request: Request):
    return _oauth_metadata(request)

@app.get("/sse")
@app.post("/sse")
async def sse_endpoint(request: Request):
    if request.method == "POST":
        body = await request.body()
        if not body:
            return JSONResponse({"ok": True})
        payload = json.loads(body.decode("utf-8"))
        response = await _handle_rpc(payload)
        if response is None:
            return JSONResponse({"ok": True})
        return JSONResponse(response)

    async def event_generator():
        try:
            queue: asyncio.Queue = asyncio.Queue()
            _sse_clients.add(queue)
            # MCP SSE handshake: tell client where to POST JSON-RPC.
            endpoint_url = str(request.base_url).rstrip("/") + "/messages"
            # MCP SSE expects a plain URL string in the endpoint event data.
            yield {"event": "endpoint", "data": endpoint_url}
            
            while True:
                if await request.is_disconnected():
                    break
                try:
                    message = await asyncio.wait_for(queue.get(), timeout=10)
                    yield {"event": "message", "data": json.dumps(message)}
                except asyncio.TimeoutError:
                    continue
        except Exception as e:
            print(f"SSE Error: {e}")
        finally:
            if 'queue' in locals():
                _sse_clients.discard(queue)

    return EventSourceResponse(
        event_generator(),
        headers={
            "Cache-Control": "no-cache",
            "Connection": "keep-alive",
            "Access-Control-Allow-Origin": "*",
            "Access-Control-Allow-Headers": "*"
        }
    )

@app.get("/mcp/sse")
@app.post("/mcp/sse")
async def mcp_sse_endpoint(request: Request):
    if request.method == "POST":
        body = await request.body()
        accept_header = request.headers.get("accept") or ""
        wants_sse = "text/event-stream" in accept_header
        print(f"[mcp] POST /mcp/sse accept={accept_header} len={len(body)} wants_sse={wants_sse}")
        response = None
        if body:
            payload = json.loads(body.decode("utf-8"))
            response = await _handle_rpc(payload)
        if wants_sse:
            return EventSourceResponse(
                _mcp_event_generator(request, response),
                headers={
                    "Cache-Control": "no-cache",
                    "Connection": "keep-alive",
                    "Access-Control-Allow-Origin": "*",
                    "Access-Control-Allow-Headers": "*"
                }
            )
        if response is None:
            return JSONResponse({"ok": True})
        return JSONResponse(response)

    print("[mcp] GET /mcp/sse")
    return EventSourceResponse(
        _mcp_event_generator(request, None),
        headers={
            "Cache-Control": "no-cache",
            "Connection": "keep-alive",
            "Access-Control-Allow-Origin": "*",
            "Access-Control-Allow-Headers": "*"
        }
    )

@app.get("/plugin_command")
async def plugin_command():
    """플러그인이 명령을 가져가는 엔드포인트"""
    if command_queue:
        command = command_queue.pop(0)
        return {"command": command}
    return {"command": None}

async def _execute_tool(tool_name: str, arguments: Dict[str, Any]) -> Dict[str, Any]:
    if tool_name == "create_roblox_part":
        # 파트 생성 명령을 큐에 추가
        command = {
            "type": "create_instance",
            "arguments": {
                "className": "Part",
                "name": arguments.get("name", "Part"),
                "properties": {
                    "Size": arguments.get("size", [4, 1, 2]),
                    "Position": arguments.get("position", [0, 5, 0]),
                    "Color": arguments.get("color", [255, 0, 0])
                }
            },
            "id": len(command_queue)
        }
        command_queue.append(command)
        
        return {
            "content": [
                {
                    "type": "text",
                    "text": f"로블록스에서 '{arguments.get('name', 'Part')}' 파트를 생성했습니다."
                }
            ]
        }
    
    elif tool_name == "create_roblox_game":
        description = arguments.get("description", "")
        game_type = arguments.get("type", "jump")
        
        # 게임 타입에 따른 기본 구조 생성
        commands = []
        
        if "빨간" in description or "red" in description.lower():
            commands.append({
                "type": "create_instance",
                "arguments": {
                    "className": "Part",
                    "name": "RedPart",
                    "properties": {
                        "Size": [4, 1, 2],
                        "Position": [0, 5, 0],
                        "Color": [255, 0, 0]
                    }
                }
            })
        
        if "파트" in description or "part" in description.lower():
            commands.append({
                "type": "create_instance", 
                "arguments": {
                    "className": "Part",
                    "name": "GamePart",
                    "properties": {
                        "Size": [4, 1, 2],
                        "Position": [0, 5, 0]
                    }
                }
            })
        
        # 명령들을 큐에 추가
        for i, cmd in enumerate(commands):
            cmd["id"] = len(command_queue) + i
            command_queue.append(cmd)
        
        return {
            "content": [
                {
                    "type": "text", 
                    "text": f"'{description}' 게임을 생성했습니다. {len(commands)}개의 오브젝트가 생성됩니다."
                }
            ]
        }
    
    return {
        "content": [
            {
                "type": "text",
                "text": f"알 수 없는 도구: {tool_name}"
            }
        ]
    }

@app.post("/tools/call")
async def call_tool(request: ToolRequest):
    """MCP 표준 도구 호출 엔드포인트"""
    return await _execute_tool(request.name, request.arguments)

async def _handle_rpc(request: Dict[str, Any]) -> Optional[Dict[str, Any]]:
    method = request.get("method")
    request_id = request.get("id")

    if method == "initialize":
        return {
            "jsonrpc": "2.0",
            "id": request_id,
            "result": {
                "protocolVersion": "2024-11-05",
                "capabilities": {"tools": {}},
                "serverInfo": {"name": "vibe-blocks", "version": "1.0.0"},
            },
        }
    if method in ("initialized", "notifications/initialized"):
        return None

    if method == "tools/list":
        return {
            "jsonrpc": "2.0",
            "id": request_id,
            "result": {"tools": MCP_TOOLS},
        }

    if method == "tools/call":
        params = request.get("params", {})
        tool_name = params.get("name", "")
        arguments = params.get("arguments", {})
        result = await _execute_tool(tool_name, arguments)
        return {"jsonrpc": "2.0", "id": request_id, "result": result}

    if method is None:
        return None

    return {
        "jsonrpc": "2.0",
        "id": request_id,
        "error": {"code": -32601, "message": f"Method not found: {method}"},
    }

@app.post("/messages")
async def messages(payload: Dict[str, Any] = Body(...)):
    response = await _handle_rpc(payload)
    if response is not None and _sse_clients:
        for queue in list(_sse_clients):
            await queue.put(response)
    return {"ok": True}

@app.post("/mcp/messages")
async def mcp_messages(payload: Dict[str, Any] = Body(...)):
    print(f"[mcp] POST /mcp/messages method={payload.get('method')}")
    response = await _handle_rpc(payload)
    if response is None:
        return {"ok": True}
    if _mcp_sse_clients:
        for queue in list(_mcp_sse_clients):
            await queue.put(response)
    return JSONResponse(response)

async def _mcp_event_generator(
    request: Request,
    initial_message: Optional[Dict[str, Any]],
):
    try:
        queue: asyncio.Queue = asyncio.Queue()
        _mcp_sse_clients.add(queue)
        base_url = str(request.base_url).rstrip("/")
        endpoint_url = base_url + "/mcp/messages"
        print(f"[mcp] SSE endpoint event {endpoint_url}")
        yield {"event": "endpoint", "data": endpoint_url}
        if initial_message is not None:
            print("[mcp] SSE initial message")
            yield {"event": "message", "data": json.dumps(initial_message)}

        while True:
            try:
                message = await asyncio.wait_for(queue.get(), timeout=10)
                yield {"event": "message", "data": json.dumps(message)}
            except asyncio.TimeoutError:
                yield {"event": "ping", "data": "{}"}
                if await request.is_disconnected():
                    break
                continue
    except Exception as e:
        print(f"MCP SSE Error: {e}")
    finally:
        if 'queue' in locals():
            _mcp_sse_clients.discard(queue)


@app.post("/plugin_result")
async def plugin_result(result: Dict[str, Any]):
    """플러그인 실행 결과"""
    print(f"플러그인 결과: {result}")
    return {"status": "received"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="localhost", port=8000)
