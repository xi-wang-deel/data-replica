from dataclasses import dataclass, field
from datetime import datetime
from typing import Dict, Optional


@dataclass
class ExecutionResult:
    """Stores the result of generating a classification structure for a table"""
    table_ref: str
    success: bool
    file_path: Optional[str]
    error: Optional[str] = None
    processing_time: float = 0.0  # Processing time in seconds


@dataclass
class PerformanceMetrics:
    """Stores performance metrics for the classification generation process"""
    start_time: datetime
    total_duration: float  # Move required fields up
    end_time: Optional[datetime] = None  # Optional fields with defaults go last
    table_metrics: Dict[str, float] = field(default_factory=dict)
    successful_tables: int = 0
    failed_tables: int = 0

    @property
    def average_table_time(self) -> float:
        """Calculate average processing time per table"""
        if not self.table_metrics:
            return 0.0
        return sum(self.table_metrics.values()) / len(self.table_metrics)

    def __str__(self) -> str:
        return (
            f"Performance Summary:\n"
            f"Start Time: {self.start_time.strftime('%Y-%m-%d %H:%M:%S')}\n"
            f"End Time: {self.end_time.strftime('%Y-%m-%d %H:%M:%S') if self.end_time else 'Not completed'}\n"
            f"Total Duration: {self.total_duration:.2f} seconds\n"
            f"Average Table Time: {self.average_table_time:.2f} seconds\n"
            f"Successful Tables: {self.successful_tables}\n"
            f"Failed Tables: {self.failed_tables}\n"
        )
