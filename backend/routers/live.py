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
        last_net_io = psutil.net_io_counters()
        last_net_time = datetime.datetime.utcnow()
        while True:
            # For live updates, we can just grab current stats directly rather than hitting the DB
            # to provide true real-time feeling (1s interval)
            cpu = psutil.cpu_percent(interval=None)
            ram = psutil.virtual_memory().percent
            gpu_stats = get_gpu_stats()
            
            now = datetime.datetime.utcnow()
            net_io = psutil.net_io_counters()
            dt = (now - last_net_time).total_seconds()
            
            rx_kbps = 0.0
            tx_kbps = 0.0
            if dt > 0:
                rx_kbps = ((net_io.bytes_recv - last_net_io.bytes_recv) / 1024) / dt
                tx_kbps = ((net_io.bytes_sent - last_net_io.bytes_sent) / 1024) / dt
            
            last_net_io = net_io
            last_net_time = now
            
            data = {
                "cpu_percent": cpu,
                "ram_percent": ram,
                "gpu_percent": gpu_stats["gpu_percent"],
                "vram_percent": gpu_stats["vram_percent"],
                "temperature": gpu_stats["temperature"],
                "power_draw_watts": gpu_stats["power_draw_watts"],
                "network_rx_kbps": max(0.0, rx_kbps),
                "network_tx_kbps": max(0.0, tx_kbps),
                "total_bytes_received": net_io.bytes_recv,
                "total_bytes_sent": net_io.bytes_sent,
            }
            await websocket.send_json(data)
            await asyncio.sleep(1) # update every 1 second
    except WebSocketDisconnect:
        print("Client disconnected from live metrics")
