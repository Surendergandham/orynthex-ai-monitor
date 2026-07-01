import sqlite3
import os

DB_PATH = os.path.join(os.path.dirname(__file__), "orynthex.db")

def migrate():
    if not os.path.exists(DB_PATH):
        print("No database found to migrate.")
        return

    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()

    columns_to_add = [
        ("client_id", "VARCHAR"),
        ("app_version", "VARCHAR"),
        ("ollama_endpoint", "VARCHAR"),
        ("current_model", "VARCHAR"),
        ("device_type", "VARCHAR"),
        ("operating_system", "VARCHAR"),
        ("manufacturer", "VARCHAR"),
        ("model_name", "VARCHAR"),
        ("last_ip_address", "VARCHAR"),
        ("first_seen", "DATETIME"),
        ("total_requests", "INTEGER"),
        ("total_tokens_generated", "INTEGER"),
        ("source_apps_json", "VARCHAR")
    ]

    for col_name, col_type in columns_to_add:
        try:
            cursor.execute(f"ALTER TABLE devices ADD COLUMN {col_name} {col_type}")
            print(f"Added column {col_name}")
        except sqlite3.OperationalError as e:
            if "duplicate column name" in str(e):
                pass
            else:
                print(f"Skipping {col_name}: {e}")

    try:
        cursor.execute("DROP INDEX IF EXISTS ix_devices_ip_address")
        cursor.execute("CREATE INDEX ix_devices_ip_address ON devices (ip_address)")
    except Exception as e:
        pass

    try:
        cursor.execute("CREATE UNIQUE INDEX IF NOT EXISTS ix_devices_client_id ON devices (client_id)")
    except Exception as e:
        pass

    conn.commit()
    conn.close()
    print("Migration complete.")

if __name__ == "__main__":
    migrate()
