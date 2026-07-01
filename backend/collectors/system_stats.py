import psutil
import datetime
import subprocess
from apscheduler.schedulers.background import BackgroundScheduler

from backend.database import SessionLocal
from backend.models import MetricSnapshot

last_net_io = None
last_net_time = None
latest_metrics_data = None
db_save_counter = 0

def get_gpu_stats():
    # Simple nvidia-smi parser (if available)
    try:
        result = subprocess.run(
            ['nvidia-smi', '--query-gpu=utilization.gpu,memory.used,memory.total,temperature.gpu,power.draw', '--format=csv,noheader,nounits'],
            capture_output=True, text=True, timeout=2
        )
        if result.returncode == 0:
            lines = result.stdout.strip().split('\n')
            if lines:
                parts = lines[0].split(', ')
                if len(parts) >= 5:
                    vram_used = float(parts[1])
                    vram_total = float(parts[2])
                    return {
                        "gpu_percent": float(parts[0]),
                        "vram_percent": (vram_used / vram_total * 100) if vram_total > 0 else 0.0,
                        "vram_used_gb": vram_used / 1024,
                        "vram_total_gb": vram_total / 1024,
                        "temperature": float(parts[3]),
                        "power_draw_watts": float(parts[4])
                    }
    except Exception:
        pass
    
    return {
        "gpu_percent": 0.0,
        "vram_percent": 0.0,
        "vram_used_gb": 0.0,
        "vram_total_gb": 0.0,
        "temperature": 0.0,
        "power_draw_watts": 0.0
    }

def collect_metrics():
    global last_net_io, last_net_time, latest_metrics_data, db_save_counter
    
    cpu = psutil.cpu_percent(interval=None)
    vm = psutil.virtual_memory()
    ram_percent = vm.percent
    ram_used_gb = vm.used / (1024**3)
    ram_total_gb = vm.total / (1024**3)
    
    gpu_stats = get_gpu_stats()
    net_io = psutil.net_io_counters()
    now = datetime.datetime.utcnow()
    
    rx_kbps = 0.0
    tx_kbps = 0.0
    
    if last_net_io is not None and last_net_time is not None:
        dt = (now - last_net_time).total_seconds()
        if dt > 0:
            rx_kbps = ((net_io.bytes_recv - last_net_io.bytes_recv) / 1024) / dt
            tx_kbps = ((net_io.bytes_sent - last_net_io.bytes_sent) / 1024) / dt
            
    last_net_io = net_io
    last_net_time = now
    
    latest_metrics_data = {
        "timestamp": now.isoformat(),
        "cpu_percent": cpu,
        "ram_percent": ram_percent,
        "ram_used_gb": ram_used_gb,
        "ram_total_gb": ram_total_gb,
        "gpu_percent": gpu_stats["gpu_percent"],
        "vram_percent": gpu_stats["vram_percent"],
        "vram_used_gb": gpu_stats["vram_used_gb"],
        "vram_total_gb": gpu_stats["vram_total_gb"],
        "temperature": gpu_stats["temperature"],
        "power_draw_watts": gpu_stats["power_draw_watts"],
        "network_rx_kbps": max(0.0, rx_kbps),
        "network_tx_kbps": max(0.0, tx_kbps),
        "total_bytes_received": net_io.bytes_recv,
        "total_bytes_sent": net_io.bytes_sent
    }
    
    db_save_counter += 1
    if db_save_counter >= 5:
        db_save_counter = 0
        save_to_db(latest_metrics_data, now)

def save_to_db(data, now):
    db = SessionLocal()
    try:
        snapshot = MetricSnapshot(
            timestamp=now,
            cpu_percent=data["cpu_percent"],
            ram_percent=data["ram_percent"],
            ram_used_gb=data["ram_used_gb"],
            ram_total_gb=data["ram_total_gb"],
            gpu_percent=data["gpu_percent"],
            vram_percent=data["vram_percent"],
            vram_used_gb=data["vram_used_gb"],
            vram_total_gb=data["vram_total_gb"],
            temperature=data["temperature"],
            power_draw_watts=data["power_draw_watts"],
            network_rx_kbps=data["network_rx_kbps"],
            network_tx_kbps=data["network_tx_kbps"],
            total_bytes_received=data["total_bytes_received"],
            total_bytes_sent=data["total_bytes_sent"]
        )
        db.add(snapshot)
        db.commit()
        
        # Keep only the last 1000 snapshots to prevent db explosion in MVP
        if db.query(MetricSnapshot).count() > 1000:
            oldest = db.query(MetricSnapshot).order_by(MetricSnapshot.timestamp.asc()).first()
            if oldest:
                db.delete(oldest)
                db.commit()
    except Exception as e:
        print(f"Error saving metrics: {e}")
    finally:
        db.close()

def start_collector():
    global last_net_io, last_net_time
    
    # Initialize psutil
    psutil.cpu_percent(interval=None)
    last_net_io = psutil.net_io_counters()
    last_net_time = datetime.datetime.utcnow()
    
    scheduler = BackgroundScheduler()
    scheduler.add_job(collect_metrics, 'interval', seconds=1)
    scheduler.start()
