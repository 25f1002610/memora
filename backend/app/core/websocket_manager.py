import os
import json
import asyncio
from typing import Dict, List
from fastapi import WebSocket
import redis.asyncio as aioredis

REDIS_URL = os.getenv("REDIS_URL", "redis://localhost:6379/0")

class ConnectionManager:
    def __init__(self):
        # Maps user_id -> list of active WebSockets
        self.active_connections: Dict[int, List[WebSocket]] = {}

    async def connect(self, websocket: WebSocket, user_id: int):
        await websocket.accept()
        if user_id not in self.active_connections:
            self.active_connections[user_id] = []
        self.active_connections[user_id].append(websocket)
        print(f"User {user_id} connected to WebSocket. Total active users: {len(self.active_connections)}")

    def disconnect(self, websocket: WebSocket, user_id: int):
        if user_id in self.active_connections:
            if websocket in self.active_connections[user_id]:
                self.active_connections[user_id].remove(websocket)
            if not self.active_connections[user_id]:
                del self.active_connections[user_id]
        print(f"User {user_id} disconnected from WebSocket.")

    async def send_personal_message(self, message: dict, user_id: int):
        if user_id in self.active_connections:
            for connection in self.active_connections[user_id]:
                try:
                    await connection.send_json(message)
                except Exception as e:
                    print(f"Error sending message to user {user_id}: {e}")

manager = ConnectionManager()

async def redis_listener():
    """Background task to listen to Redis Pub/Sub and route to WebSockets."""
    print("Starting Redis Pub/Sub listener...")
    while True:
        try:
            redis = aioredis.from_url(REDIS_URL)
            pubsub = redis.pubsub()
            await pubsub.subscribe("memora_events")
            print("Successfully subscribed to Redis channel 'memora_events'")
            
            async for message in pubsub.listen():
                if message["type"] == "message":
                    try:
                        data = json.loads(message["data"])
                        user_id = data.get("user_id")
                        event = data.get("event")
                        event_data = data.get("data")
                        
                        if user_id is not None:
                            await manager.send_personal_message({
                                "event": event,
                                "data": event_data
                            }, user_id)
                    except Exception as e:
                        print(f"Error processing Redis Pub/Sub message: {e}")
        except Exception as e:
            print(f"Redis listener connection failed: {e}. Retrying in 5 seconds...")
            await asyncio.sleep(5)
