#!/usr/bin/env python3
import json
import sys
import asyncio
import httpx
from typing import Dict, Any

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

def send_response(response: Dict[str, Any]):
    """Send JSON response to stdout"""
    print(json.dumps(response), flush=True)

async def call_roblox_plugin(command: Dict[str, Any]) -> Dict[str, Any]:
    """Call Roblox plugin via HTTP"""
    try:
        async with httpx.AsyncClient() as client:
            response = await client.post("http://localhost:8000/plugin_command", json=command)
            return {"success": True, "result": response.text}
    except Exception as e:
        return {"success": False, "error": str(e)}

async def handle_tool_call(tool_name: str, arguments: Dict[str, Any]) -> Dict[str, Any]:
    """Handle tool execution"""
    if tool_name == "create_roblox_part":
        command = {
            "action": "create_part",
            "data": {
                "name": arguments.get("name", "Part"),
                "size": arguments.get("size", [4, 1, 2]),
                "position": arguments.get("position", [0, 10, 0]),
                "color": arguments.get("color", [255, 0, 0])
            }
        }
        return await call_roblox_plugin(command)
    
    elif tool_name == "create_roblox_game":
        command = {
            "action": "create_game",
            "data": {
                "description": arguments.get("description", ""),
                "type": arguments.get("type", "jump")
            }
        }
        return await call_roblox_plugin(command)
    
    else:
        return {"success": False, "error": f"Unknown tool: {tool_name}"}

async def main():
    """Main MCP stdio loop"""
    while True:
        try:
            line = input()
            if not line:
                continue
                
            request = json.loads(line)
            
            if request.get("method") == "initialize":
                response = {
                    "jsonrpc": "2.0",
                    "id": request.get("id"),
                    "result": {
                        "protocolVersion": "2024-11-05",
                        "capabilities": {
                            "tools": {}
                        },
                        "serverInfo": {
                            "name": "vibe-blocks",
                            "version": "1.0.0"
                        }
                    }
                }
                send_response(response)
                
            elif request.get("method") == "tools/list":
                response = {
                    "jsonrpc": "2.0",
                    "id": request.get("id"),
                    "result": {
                        "tools": MCP_TOOLS
                    }
                }
                send_response(response)
                
            elif request.get("method") == "tools/call":
                params = request.get("params", {})
                tool_name = params.get("name")
                arguments = params.get("arguments", {})
                
                result = await handle_tool_call(tool_name, arguments)
                
                response = {
                    "jsonrpc": "2.0",
                    "id": request.get("id"),
                    "result": {
                        "content": [
                            {
                                "type": "text",
                                "text": json.dumps(result)
                            }
                        ]
                    }
                }
                send_response(response)
                
        except EOFError:
            break
        except Exception as e:
            error_response = {
                "jsonrpc": "2.0",
                "id": request.get("id") if 'request' in locals() else None,
                "error": {
                    "code": -32603,
                    "message": str(e)
                }
            }
            send_response(error_response)

if __name__ == "__main__":
    asyncio.run(main())
