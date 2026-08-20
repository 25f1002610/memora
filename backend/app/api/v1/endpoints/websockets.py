from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from jose import jwt, JWTError
from app.core.config import settings
from app.schemas.user import TokenPayload
from app.core.websocket_manager import manager

router = APIRouter()

def verify_token(token: str) -> int:
    try:
        payload = jwt.decode(token, settings.SECRET_KEY, algorithms=["HS256"])
        token_data = TokenPayload(**payload)
        if token_data.sub is None:
            return None
        return int(token_data.sub)
    except (JWTError, ValueError):
        return None

@router.websocket("/ws/{token}")
async def websocket_endpoint(websocket: WebSocket, token: str):
    user_id = verify_token(token)
    if user_id is None:
        print("WebSocket connection rejected: invalid token")
        await websocket.close(code=4001)
        return
        
    await manager.connect(websocket, user_id)
    try:
        while True:
            # We keep the connection open and listen for any messages (heartbeats, etc.)
            data = await websocket.receive_text()
            # In the future we can handle incoming messages here, e.g. ping/pong
            await websocket.send_text(f"Message received: {data}")
    except WebSocketDisconnect:
        manager.disconnect(websocket, user_id)
    except Exception as e:
        print(f"WebSocket error for user {user_id}: {e}")
        manager.disconnect(websocket, user_id)
