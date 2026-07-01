from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from sqlalchemy import func
import datetime
import json

from backend.database import get_db
from backend import models

router = APIRouter(prefix="/api/dashboard", tags=["dashboard"])

@router.get("/")
def get_dashboard_summary(db: Session = Depends(get_db)):
    # Latest metrics
    latest_metric = db.query(models.MetricSnapshot).order_by(models.MetricSnapshot.timestamp.desc()).first()
    
    # Active clients (last 2 minutes)
    two_mins_ago = datetime.datetime.utcnow() - datetime.timedelta(minutes=2)
    active_devices = db.query(models.Device).filter(models.Device.last_seen >= two_mins_ago).all()
    active_clients_count = len(active_devices)
    
    active_clients_list = []
    for d in active_devices:
        app = "Unknown App"
        if d.source_apps_json:
            try:
                apps = json.loads(d.source_apps_json)
                if apps:
                    app = apps[-1]
            except:
                pass
        
        active_clients_list.append({
            "client_id": d.client_id,
            "device_name": d.device_name,
            "app_name": app,
            "platform": d.operating_system,
            "last_seen": d.last_seen.isoformat(),
            "current_model": d.current_model or "Unknown Model"
        })
    
    # Total requests
    total_requests = db.query(models.RequestLog).count()
    
    return {
        "status": "online" if latest_metric else "unknown",
        "latest_metrics": latest_metric,
        "active_clients_count": active_clients_count,
        "active_clients_list": active_clients_list,
        "total_requests": total_requests
    }
