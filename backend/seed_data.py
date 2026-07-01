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

    # 3. Seed Devices
    if db.query(Device).count() == 0:
        d1 = Device(
            device_name="MacBook Pro", 
            device_type="laptop",
            operating_system="macOS",
            manufacturer="Apple",
            model_name="M3 Max",
            ip_address="100.10.10.1", 
            last_ip_address="192.168.1.15",
            first_seen=datetime.datetime.utcnow() - datetime.timedelta(days=30),
            last_seen=datetime.datetime.utcnow(), 
            total_requests=150, 
            total_tokens_generated=150000,
            favorite_model="llama3:8b",
            source_apps_json='["Cursor", "Terminal"]'
        )
        d2 = Device(
            device_name="iPhone 15", 
            device_type="mobile",
            operating_system="iOS",
            manufacturer="Apple",
            model_name="Pro Max",
            ip_address="100.10.10.2", 
            last_ip_address="192.168.1.20",
            first_seen=datetime.datetime.utcnow() - datetime.timedelta(days=15),
            last_seen=datetime.datetime.utcnow() - datetime.timedelta(minutes=5), 
            total_requests=20, 
            total_tokens_generated=5000,
            favorite_model="gemma2:9b",
            source_apps_json='["Shortcuts"]'
        )
        d3 = Device(
            device_name="Desktop AI Rig",
            device_type="server",
            operating_system="Windows",
            manufacturer="Custom",
            model_name="RTX 4090",
            ip_address="127.0.0.1",
            last_ip_address="127.0.0.1",
            first_seen=datetime.datetime.utcnow() - datetime.timedelta(days=60),
            last_seen=datetime.datetime.utcnow(),
            total_requests=800,
            total_tokens_generated=8000000,
            favorite_model="qwen2:7b",
            source_apps_json='["YouTube Insight", "Ollama WebUI"]'
        )
        db.add_all([d1, d2, d3])
        db.commit()

    # 4. Seed Requests
    if db.query(RequestLog).count() == 0:
        models = ["llama3:8b", "qwen2:7b", "gemma2:9b", "phi3:mini"]
        apps = ["YouTube Insight", "Ollama WebUI", "Cursor"]
        devices = db.query(Device).all()
        now = datetime.datetime.utcnow()
        
        for i in range(100):
            time_offset = now - datetime.timedelta(hours=random.randint(0, 24), minutes=random.randint(0, 60))
            device = random.choice(devices)
            model = random.choice(models)
            app = random.choice(apps)
            duration = random.uniform(500, 5000)
            tokens = int(duration / 30) # rough estimate
            
            req = RequestLog(
                server_id=server.id,
                device_id=device.id,
                timestamp=time_offset,
                client_ip=device.ip_address,
                device_name=device.device_name,
                source_app=app,
                endpoint="/api/generate",
                model_name=model,
                duration_ms=duration,
                prompt_tokens=50,
                completion_tokens=tokens - 50,
                total_tokens=tokens,
                tokens_per_second=(tokens / (duration / 1000)),
                status_code=200
            )
            db.add(req)
        db.commit()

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
