from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from sqlalchemy import func

from backend.database import get_db
from backend import models

router = APIRouter(prefix="/api/dashboard", tags=["dashboard"])

@router.get("/")
def get_dashboard_summary(db: Session = Depends(get_db)):
    # Latest metrics
    latest_metric = db.query(models.MetricSnapshot).order_by(models.MetricSnapshot.timestamp.desc()).first()
    
    # Total devices
    total_devices = db.query(models.Device).count()
    
    # Total requests
    total_requests = db.query(models.RequestLog).count()
    
    return {
        "status": "online" if latest_metric else "unknown",
        "latest_metrics": latest_metric,
        "total_devices": total_devices,
        "total_requests": total_requests
    }
