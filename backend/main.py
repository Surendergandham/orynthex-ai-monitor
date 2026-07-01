from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from backend.database import engine
from sqlalchemy import text
from backend.models import Base
from backend.routers import telemetry, models, dashboard, live, devices, requests, analytics, logs, settings, server, ollama, topology, health
from backend import models, migrate_db
from backend.collectors.system_stats import start_collector

# Ensure DB schema is migrated/updated for SQLite columns
migrate_db.migrate()

# Create database tables
Base.metadata.create_all(bind=engine)

# Migration
try:
    with engine.begin() as conn:
        conn.execute(text("ALTER TABLE metric_snapshots ADD COLUMN ram_used_gb FLOAT DEFAULT 0.0"))
        conn.execute(text("ALTER TABLE metric_snapshots ADD COLUMN ram_total_gb FLOAT DEFAULT 0.0"))
        conn.execute(text("ALTER TABLE metric_snapshots ADD COLUMN vram_used_gb FLOAT DEFAULT 0.0"))
        conn.execute(text("ALTER TABLE metric_snapshots ADD COLUMN vram_total_gb FLOAT DEFAULT 0.0"))
except Exception:
    pass # Columns already exist

app = FastAPI(title="Orynthex Monitor API")

@app.on_event("startup")
def startup_event():
    start_collector()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(telemetry.router)
app.include_router(models.router)
app.include_router(dashboard.router)
app.include_router(live.router)
app.include_router(devices.router)
app.include_router(requests.router)
app.include_router(analytics.router)
app.include_router(logs.router)
app.include_router(settings.router)
app.include_router(server.router)
app.include_router(ollama.router)
app.include_router(topology.router)
app.include_router(health.router)

@app.get("/")
def read_root():
    return {"message": "Orynthex Monitor API is running"}
