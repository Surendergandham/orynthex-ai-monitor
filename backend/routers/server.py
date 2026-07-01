from fastapi import APIRouter
from backend.utils.server_executor import executor
import psutil
import datetime

router = APIRouter(prefix="/api/server", tags=["server"])

_boot_time = datetime.datetime.fromtimestamp(psutil.boot_time())

@router.get("/status")
def get_server_status():
    uptime = datetime.datetime.now() - _boot_time
    
    # Calculate simple uptime string
    days, seconds = uptime.days, uptime.seconds
    hours = seconds // 3600
    minutes = (seconds % 3600) // 60
    
    if days > 0:
        uptime_str = f"{days}d {hours}h"
    else:
        uptime_str = f"{hours}h {minutes}m"
        
    return {
        "status": "online",
        "uptime": uptime_str,
        "cpu_percent": psutil.cpu_percent(),
        "ram_percent": psutil.virtual_memory().percent,
        "active_requests": 0 # This would realistically come from an active connection pool count
    }

@router.post("/restart")
def restart_server():
    return executor.restart_server()

@router.post("/shutdown")
def shutdown_server():
    return executor.shutdown_server()

@router.post("/restart_backend")
def restart_backend():
    return executor.restart_backend()
