import sys
import os
import datetime
import random

sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from backend.database import SessionLocal, engine
from backend.models import Base, Server, MetricSnapshot, Device, RequestLog, Setting, SystemLog
import json

def seed():
    Base.metadata.create_all(bind=engine)
    db = SessionLocal()
    
    # 1. Seed Server
    if db.query(Server).count() == 0:
        server = Server(name="Desktop AI Rig", ip_address="127.0.0.1")
        db.add(server)
        db.commit()
        db.refresh(server)
    else:
        server = db.query(Server).first()

    # 2. Seed MetricSnapshots for the last hour
    if db.query(MetricSnapshot).count() == 0:
        now = datetime.datetime.utcnow()
        for i in range(60): # 1 snapshot per minute for last hour
            time_offset = now - datetime.timedelta(minutes=60 - i)
            cpu = random.uniform(10.0, 95.0)
            ram = random.uniform(30.0, 80.0)
            gpu = random.uniform(0.0, 100.0)
            vram = random.uniform(10.0, 95.0)
            temp = random.uniform(40.0, 85.0)
            power = random.uniform(50.0, 350.0)
            
            snapshot = MetricSnapshot(
                server_id=server.id,
                timestamp=time_offset,
                cpu_percent=cpu,
                ram_percent=ram,
                gpu_percent=gpu,
                vram_percent=vram,
                temperature=temp,
                power_draw_watts=power
            )
            db.add(snapshot)
        db.commit()

    # 3. Devices are intentionally omitted to avoid fake metrics.
    # 4. RequestLogs are intentionally omitted to avoid fake metrics.

    # 5. Seed Settings
    if db.query(Setting).count() == 0:
        settings = [
            Setting(key="gpt4o_input_per_million", value="5.0"),
            Setting(key="gpt4o_output_per_million", value="15.0"),
            Setting(key="claude_input_per_million", value="3.0"),
            Setting(key="claude_output_per_million", value="15.0"),
            Setting(key="power_draw_watts", value="400.0"),
            Setting(key="cost_per_kwh", value="0.10"), # USD for example, user can change
            Setting(key="currency", value="USD"),
        ]
        db.add_all(settings)
        db.commit()

    # 6. Seed System Logs
    if db.query(SystemLog).count() == 0:
        sources = ["Ollama", "System", "YouTube Insight", "Local AI", "Monitor", "Server"]
        levels = ["INFO", "INFO", "INFO", "WARNING", "ERROR", "DEBUG", "SUCCESS"]
        now = datetime.datetime.utcnow()
        logs = []
        for i in range(150):
            time_offset = now - datetime.timedelta(minutes=random.randint(0, 60*24))
            level = random.choice(levels)
            source = random.choice(sources)
            msg = f"Routine event from {source}"
            if level == "ERROR":
                msg = f"Failed to connect to {source} endpoint."
            elif level == "WARNING":
                msg = f"High latency detected in {source}."
            elif level == "SUCCESS":
                msg = f"{source} task completed successfully."
            
            meta = {}
            if random.random() > 0.5:
                meta = {"ip": "127.0.0.1", "duration": random.randint(10, 500)}
                
            logs.append(SystemLog(
                timestamp=time_offset,
                level=level,
                source=source,
                message=msg,
                metadata_json=json.dumps(meta) if meta else None
            ))
        db.add_all(logs)
        db.commit()

    db.close()
    print("Seed data inserted successfully.")

if __name__ == "__main__":
    seed()
