import os
import platform
import subprocess
from backend.database import SessionLocal
from backend.models import Setting

class ServerCommandExecutor:
    def __init__(self):
        self.os_type = platform.system()

    def _is_enabled(self):
        db = SessionLocal()
        try:
            setting = db.query(Setting).filter(Setting.key == "dev_enable_server_actions").first()
            return setting and setting.value.lower() == "true"
        finally:
            db.close()

    def restart_server(self):
        if not self._is_enabled():
            return {"status": "simulated", "message": "Server restart simulated."}
            
        if self.os_type == "Windows":
            return self._run_command("shutdown /r /t 0")
        elif self.os_type == "Linux" or self.os_type == "Darwin":
            return self._run_command("sudo reboot")
        return {"error": "Unsupported OS"}

    def shutdown_server(self):
        if not self._is_enabled():
            return {"status": "simulated", "message": "Server shutdown simulated."}
            
        if self.os_type == "Windows":
            return self._run_command("shutdown /s /t 0")
        elif self.os_type == "Linux" or self.os_type == "Darwin":
            return self._run_command("sudo shutdown -h now")
        return {"error": "Unsupported OS"}

    def restart_backend(self):
        if not self._is_enabled():
            return {"status": "simulated", "message": "Backend restart simulated."}
        
        # Typically handled via systemctl or a process manager
        if self.os_type == "Linux":
            return self._run_command("sudo systemctl restart orynthex-ai-monitor")
        return {"status": "error", "message": "Backend restart only supported via systemctl on Linux currently."}

    def _run_command(self, cmd: str):
        try:
            # We don't actually want to shut down the host during testing,
            # but this is the real implementation path if the flag is true.
            subprocess.run(cmd.split(), check=True)
            return {"status": "success", "message": f"Executed: {cmd}"}
        except subprocess.CalledProcessError as e:
            return {"status": "error", "message": str(e)}

executor = ServerCommandExecutor()
