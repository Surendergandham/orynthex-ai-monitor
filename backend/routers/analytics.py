from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from sqlalchemy import func
import datetime
from typing import Optional

from backend.database import SessionLocal
from backend.models import RequestLog, Setting, Device

router = APIRouter(prefix="/api/analytics", tags=["analytics"])

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

def _get_time_filter(time_range: str):
    now = datetime.datetime.utcnow()
    if time_range == "lastHour":
        return now - datetime.timedelta(hours=1)
    elif time_range == "today":
        return now.replace(hour=0, minute=0, second=0, microsecond=0)
    elif time_range == "sevenDays":
        return now - datetime.timedelta(days=7)
    elif time_range == "thirtyDays":
        return now - datetime.timedelta(days=30)
    elif time_range == "ninetyDays":
        return now - datetime.timedelta(days=90)
    else: # all
        return datetime.datetime.min

def _get_settings(db: Session):
    settings = db.query(Setting).all()
    return {s.key: s.value for s in settings}

@router.get("/summary")
def get_summary(time_range: str = Query("all"), db: Session = Depends(get_db)):
    start_time = _get_time_filter(time_range)
    
    query = db.query(
        func.count(RequestLog.id).label('total_requests'),
        func.sum(RequestLog.total_tokens).label('total_tokens'),
        func.sum(RequestLog.prompt_tokens).label('prompt_tokens'),
        func.sum(RequestLog.completion_tokens).label('completion_tokens'),
        func.avg(RequestLog.duration_ms).label('avg_duration')
    ).filter(RequestLog.timestamp >= start_time).first()
    
    # Calculate costs
    settings = _get_settings(db)
    gpt4_in = float(settings.get("gpt4o_input_per_million", 5)) / 1000000
    gpt4_out = float(settings.get("gpt4o_output_per_million", 15)) / 1000000
    
    prompt = query.prompt_tokens or 0
    completion = query.completion_tokens or 0
    
    openai_cost = (prompt * gpt4_in) + (completion * gpt4_out)
    
    return {
        "total_requests": query.total_requests or 0,
        "total_tokens": query.total_tokens or 0,
        "avg_duration_ms": query.avg_duration or 0,
        "estimated_openai_cost": openai_cost
    }

@router.get("/costs")
def get_costs(time_range: str = Query("all"), db: Session = Depends(get_db)):
    start_time = _get_time_filter(time_range)
    
    query = db.query(
        func.sum(RequestLog.prompt_tokens).label('prompt_tokens'),
        func.sum(RequestLog.completion_tokens).label('completion_tokens'),
        func.sum(RequestLog.duration_ms).label('total_duration')
    ).filter(RequestLog.timestamp >= start_time).first()
    
    prompt = query.prompt_tokens or 0
    completion = query.completion_tokens or 0
    duration_hrs = (query.total_duration or 0) / 1000 / 3600
    
    settings = _get_settings(db)
    
    gpt4_in = float(settings.get("gpt4o_input_per_million", 5)) / 1000000
    gpt4_out = float(settings.get("gpt4o_output_per_million", 15)) / 1000000
    claude_in = float(settings.get("claude_input_per_million", 3)) / 1000000
    claude_out = float(settings.get("claude_output_per_million", 15)) / 1000000
    
    power = float(settings.get("power_draw_watts", 400))
    kwh_cost = float(settings.get("cost_per_kwh", 0.10))
    currency = settings.get("currency", "USD")
    
    openai = (prompt * gpt4_in) + (completion * gpt4_out)
    claude = (prompt * claude_in) + (completion * claude_out)
    electricity = (power / 1000) * duration_hrs * kwh_cost
    
    net_savings = openai - electricity # Compare against most expensive
    
    return {
        "estimated_openai_cost": openai,
        "estimated_claude_cost": claude,
        "estimated_electricity_cost": electricity,
        "net_savings": net_savings,
        "currency": currency
    }

@router.get("/trends")
def get_trends(time_range: str = Query("sevenDays"), db: Session = Depends(get_db)):
    start_time = _get_time_filter(time_range)
    
    # Simple hourly grouping for SQLite
    query = db.query(
        func.strftime('%Y-%m-%d %H:00:00', RequestLog.timestamp).label('bucket'),
        func.count(RequestLog.id).label('requests'),
        func.sum(RequestLog.total_tokens).label('tokens')
    ).filter(
        RequestLog.timestamp >= start_time
    ).group_by(
        'bucket'
    ).order_by(
        'bucket'
    ).all()
    
    return [
        {
            "timestamp": row[0],
            "requests": row[1],
            "tokens": row[2] or 0
        } for row in query
    ]

@router.get("/models")
def get_top_models(time_range: str = Query("all"), db: Session = Depends(get_db)):
    start_time = _get_time_filter(time_range)
    query = db.query(
        RequestLog.model_name,
        func.count(RequestLog.id).label('requests'),
        func.sum(RequestLog.total_tokens).label('tokens')
    ).filter(RequestLog.timestamp >= start_time).group_by(RequestLog.model_name).order_by(desc('requests')).limit(10).all()
    
    return [{"model_name": row[0], "requests": row[1], "tokens": row[2] or 0} for row in query if row[0]]

@router.get("/devices")
def get_top_devices(time_range: str = Query("all"), db: Session = Depends(get_db)):
    start_time = _get_time_filter(time_range)
    query = db.query(
        RequestLog.device_name,
        func.count(RequestLog.id).label('requests'),
        func.sum(RequestLog.total_tokens).label('tokens')
    ).filter(RequestLog.timestamp >= start_time).group_by(RequestLog.device_name).order_by(desc('requests')).limit(10).all()
    
    return [{"device_name": row[0], "requests": row[1], "tokens": row[2] or 0} for row in query if row[0]]

@router.get("/apps")
def get_top_apps(time_range: str = Query("all"), db: Session = Depends(get_db)):
    start_time = _get_time_filter(time_range)
    query = db.query(
        RequestLog.source_app,
        func.count(RequestLog.id).label('requests'),
        func.sum(RequestLog.total_tokens).label('tokens')
    ).filter(RequestLog.timestamp >= start_time).group_by(RequestLog.source_app).order_by(desc('requests')).limit(10).all()
    
    return [{"source_app": row[0], "requests": row[1], "tokens": row[2] or 0} for row in query if row[0]]

@router.get("/achievements")
def get_achievements(db: Session = Depends(get_db)):
    total_reqs = db.query(RequestLog).count()
    total_tokens = db.query(func.sum(RequestLog.total_tokens)).scalar() or 0
    
    achievements = []
    if total_reqs >= 1:
        achievements.append("First Request")
    if total_reqs >= 1000:
        achievements.append("1k Requests")
    if total_reqs >= 10000:
        achievements.append("10k Requests")
    if total_tokens >= 1000000:
        achievements.append("1M Tokens")
        
    # Mocking uptime and streak for now
    achievements.append("24 Hour Uptime")
    
    return achievements
