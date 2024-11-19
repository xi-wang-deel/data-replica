from dataclasses import dataclass, field
from typing import Dict, FrozenSet, Mapping, List, Optional, Set, NamedTuple
from airflow.dags.classification.models.base import ExecutionResult, PerformanceMetrics


@dataclass(frozen=True)
class ColumnClassifications(Mapping):
    """Immutable mapping of column names to their classifiers"""
    _data: Dict[str, FrozenSet[str]]

    def __getitem__(self, key: str) -> FrozenSet[str]:
        return self._data[key.lower()]

    def __iter__(self):
        return iter(self._data)

    def __len__(self) -> int:
        return len(self._data)


@dataclass
class DatabaseConfig:
    """Configuration for a single database processing job"""
    name: str
    tables: Optional[List[str]] = None

    def __str__(self) -> str:
        if self.tables:
            return f"{self.name} (tables: {', '.join(self.tables)})"
        return self.name


@dataclass
class DatabaseResult:
    """Results for a single database processing job"""
    database: str
    execution_results: List[ExecutionResult]
    performance_metrics: PerformanceMetrics

    def __str__(self) -> str:
        return (
            f"\nDatabase: {self.database}\n"
            f"{'='*50}\n"
            f"{self.performance_metrics}\n"
            f"Failed Tables: {len([r for r in self.execution_results if not r.success])}"
        )


@dataclass
class TableInfo:
    """Represents information about a table and its columns using sets for efficient lookups"""
    table_reference: str
    columns: Dict[str, Set[str]] = field(default_factory=dict)

    def add_column(self, name: str, classifiers: list[str]) -> None:
        """Add a column with its classifiers"""
        self.columns[name] = set(classifiers)

    def get_columns_by_classifier(self, classifier: str) -> Set[str]:
        """Get all columns that have a specific classifier"""
        return {col_name for col_name, col_classifiers in self.columns.items()
                if classifier in col_classifiers}

    def __str__(self) -> str:
        return (
                f"Table: {self.table_reference}\n"
                f"Columns with classifiers:\n"
                + "\n".join(
                    f"  - {col_name}: {sorted(list(classifiers)) if classifiers else 'No classifiers'}"
                    for col_name, classifiers in self.columns.items())
        )


class ClassifierDiff(NamedTuple):
    """Represents changes in classifiers for a column"""
    added: Set[str]
    removed: Set[str]
    column_name: str


class TableDiff(NamedTuple):
    """Represents changes in a table's structure and classifications"""
    new_columns: Set[str]
    removed_columns: Set[str]
    modified_columns: Dict[str, ClassifierDiff]
    table_reference: str


class YamlDiffResult:
    """Contains the complete diff results between two YAML files"""

    def __init__(self):
        self.new_tables: Set[str] = set()
        self.removed_tables: Set[str] = set()
        self.modified_tables: Dict[str, TableDiff] = {}

    def has_changes(self) -> bool:
        return bool(self.new_tables or self.removed_tables or self.modified_tables)

    def __str__(self) -> str:
        return (
            f"Changes Summary:\n"
            f"New Tables: {len(self.new_tables)}\n"
            f"Removed Tables: {len(self.removed_tables)}\n"
            f"Modified Tables: {len(self.modified_tables)}"
        )
