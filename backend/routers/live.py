from fastapi import APIRouter, WebSocket, WebSocketDisconnect
import asyncio

from backend.database import SessionLocal
from backend import models
from backend.collectors.system_stats import get_gpu_stats
import psutil
import datetime

router = APIRouter(prefix="/ws", tags=["live"])

@router.websocket("/metrics")
async def websocket_metrics(websocket: WebSocket):
    await websocket.accept()
    try:
        while True:
            from backend.collectors.system_stats import latest_metrics_data
            if latest_metrics_data:
                await websocket.send_json(latest_metrics_data)
            await asyncio.sleep(1) # update every 1 second
    except WebSocketDisconnect:
        print("Client disconnected from live metrics")
