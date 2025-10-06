import json
from typing import Dict, Any, Optional
from pathlib import Path
from datetime import datetime
import traceback


def write_json_file(data: Dict[str, Any], file_path: Path) -> None:
    """Helper function to write JSON files with consistent formatting"""
    with open(file_path, 'w') as f:
        json.dump(data, f, indent=2, default=str)


def write_error_to_storage(storage, relative_path: str, error: Exception, snapshot_path: str = None):
    """Helper function to write errors to storage backend"""
    error_data = {
        "timestamp": datetime.now().isoformat(),
        "error_type": type(error).__name__,
        "error_message": str(error),
        "traceback": traceback.format_exc(),
        "previous_snapshot": snapshot_path
    }
    storage.put_object(
        f"{relative_path}/error.json",
        json.dumps(error_data, indent=2, default=str)
    )


def get_date_time_paths(timestamp: Optional[datetime] = None) -> tuple[Path, Path]:
    """Get consistent date and time paths for the new structure"""
    if timestamp is None:
        timestamp = datetime.now()

    date_str = timestamp.strftime("%Y%m%d")
    time_str = timestamp.strftime("%H%M%S")

    # Create paths for the new structure
    base_path = Path("./s3_mock/snowflake_snapshots/raw")
    date_path = base_path / date_str
    time_path = date_path / time_str

    return date_path, time_path
