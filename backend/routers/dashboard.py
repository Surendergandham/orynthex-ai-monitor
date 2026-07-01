from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from sqlalchemy import func
import datetime

from backend.database import get_db
from backend import models

router = APIRouter(prefix="/api/dashboard", tags=["dashboard"])

@router.get("/")
def get_dashboard_summary(db: Session = Depends(get_db)):
    # Latest metrics
    latest_metric = db.query(models.MetricSnapshot).order_by(models.MetricSnapshot.timestamp.desc()).first()
    
    # Active clients (last 5 minutes)
    five_mins_ago = datetime.datetime.utcnow() - datetime.timedelta(minutes=5)
    active_clients = db.query(models.Device).filter(models.Device.last_seen >= five_mins_ago).count()
    
    # Total requests
    total_requests = db.query(models.RequestLog).count()
    
    return {
        "status": "online" if latest_metric else "unknown",
        "latest_metrics": latest_metric,
        "active_clients": active_clients,
        "total_requests": total_requests
    }
