from fastapi import APIRouter, HTTPException, Depends
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import List
import json
import datetime

from backend.database import SessionLocal
from backend.models import Device, RequestLog

router = APIRouter(prefix="/api/devices", tags=["devices"])

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

@router.get("/")
def get_devices(db: Session = Depends(get_db)):
    devices = db.query(Device).all()
    # Serialize for frontend
    result = []
    for d in devices:
        result.append({
            "id": d.id,
            "device_name": d.device_name,
            "device_type": d.device_type,
            "operating_system": d.operating_system,
            "ip_address": d.ip_address,
            "last_seen": d.last_seen.isoformat() if d.last_seen else None,
            "is_online": (datetime.datetime.utcnow() - d.last_seen).total_seconds() < 60 if d.last_seen else False,
            "total_requests": d.total_requests,
            "total_tokens_generated": d.total_tokens_generated,
            "favorite_model": d.favorite_model,
            "source_apps": json.loads(d.source_apps_json) if d.source_apps_json else []
        })
    return result

@router.get("/{device_id}")
def get_device_details(device_id: int, db: Session = Depends(get_db)):
    device = db.query(Device).filter(Device.id == device_id).first()
    if not device:
        raise HTTPException(status_code=404, detail="Device not found")
        
    # Get top models for this device
    top_models_query = db.query(RequestLog.model_name, func.count(RequestLog.id).label('req_count'))\
        .filter(RequestLog.device_id == device_id)\
        .group_by(RequestLog.model_name)\
        .order_by(func.count(RequestLog.id).desc())\
        .limit(5).all()
        
    top_models = [{"model_name": m[0], "requests": m[1]} for m in top_models_query if m[0]]
    
    # Get latest requests
    latest_requests_query = db.query(RequestLog)\
        .filter(RequestLog.device_id == device_id)\
        .order_by(RequestLog.timestamp.desc())\
        .limit(10).all()
        
    latest_requests = [{
        "id": r.id,
        "timestamp": r.timestamp.isoformat() if r.timestamp else None,
        "source_app": r.source_app,
        "model_name": r.model_name,
        "duration_ms": r.duration_ms,
        "total_tokens": r.total_tokens
    } for r in latest_requests_query]
        
    return {
        "id": device.id,
        "device_name": device.device_name,
        "device_type": device.device_type,
        "operating_system": device.operating_system,
        "ip_address": device.ip_address,
        "first_seen": device.first_seen.isoformat() if device.first_seen else None,
        "last_seen": device.last_seen.isoformat() if device.last_seen else None,
        "is_online": (datetime.datetime.utcnow() - device.last_seen).total_seconds() < 60 if device.last_seen else False,
        "total_requests": device.total_requests,
        "total_tokens_generated": device.total_tokens_generated,
        "favorite_model": device.favorite_model,
        "source_apps": json.loads(device.source_apps_json) if device.source_apps_json else [],
        "top_models": top_models,
        "latest_requests": latest_requests
    }

@router.get("/{device_id}/metrics")
def get_device_metrics(device_id: int, db: Session = Depends(get_db)):
    # Returns requests and tokens grouped by hour for the last 24 hours
    now = datetime.datetime.utcnow()
    yesterday = now - datetime.timedelta(days=1)
    
    # SQLite friendly grouping (formatting as YYYY-MM-DD HH:00:00)
    metrics_query = db.query(
        func.strftime('%Y-%m-%d %H:00:00', RequestLog.timestamp).label('hour'),
        func.count(RequestLog.id).label('request_count'),
        func.sum(RequestLog.total_tokens).label('token_count')
    ).filter(
        RequestLog.device_id == device_id,
        RequestLog.timestamp >= yesterday
    ).group_by(
        'hour'
    ).order_by(
        'hour'
    ).all()
    
    return [
        {
            "timestamp": m[0],
            "requests": m[1],
            "tokens": m[2] or 0
        } for m in metrics_query
    ]
