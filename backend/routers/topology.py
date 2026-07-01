from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from sqlalchemy import func
import datetime

from backend.database import SessionLocal
from backend.models import Server, Device, RequestLog

router = APIRouter(prefix="/api/topology", tags=["topology"])

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

@router.get("/")
def get_topology(db: Session = Depends(get_db)):
    # 1. Server Node
    nodes = []
    edges = []
    
    nodes.append({
        "id": "server",
        "type": "server",
        "label": "AI Server",
        "status": "online"
    })
    
    # 2. Devices
    devices = db.query(Device).all()
    now = datetime.datetime.utcnow()
    
    for d in devices:
        is_online = d.last_seen and (now - d.last_seen).total_seconds() < 120
        nodes.append({
            "id": f"device_{d.id}",
            "type": "device",
            "label": d.device_name or "Unknown Device",
            "status": "online" if is_online else "offline"
        })
        
        edges.append({
            "source": f"device_{d.id}",
            "target": "server",
            "active": is_online
        })
    
    # 3. Applications
    apps = db.query(
        RequestLog.device_id,
        RequestLog.source_app,
        func.max(RequestLog.timestamp).label('last_seen')
    ).group_by(RequestLog.device_id, RequestLog.source_app).all()
    
    app_id_counter = 0
    for app in apps:
        app_id_counter += 1
        device_id = app[0]
        app_name = app[1] or "Unknown App"
        last_seen = app[2]
        is_active = last_seen and (now - last_seen).total_seconds() < 300
        
        node_id = f"app_{app_id_counter}"
        nodes.append({
            "id": node_id,
            "type": "app",
            "label": app_name,
            "status": "online" if is_active else "offline"
        })
        
        edges.append({
            "source": node_id,
            "target": f"device_{device_id}",
            "active": is_active
        })

    return {
        "nodes": nodes,
        "edges": edges
    }
