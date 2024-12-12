from dataclasses import dataclass
from datetime import datetime
from typing import Dict, Set, Optional, List, TypedDict, Union


@dataclass(frozen=True)
class ColumnChange:
    name: str
    is_new: bool
    previous_type: Optional[str] = None


@dataclass(frozen=True)
class TableChanges:
    table_reference: str
    new_columns: Set[str]
    modified_columns: Dict[str, ColumnChange]
    last_modified: datetime
    modified_by: str
    is_new_table: bool


class TableChangeData(TypedDict):
    """Type definition for table change data structure"""
    new_columns: List[str]
    modified_by: str
    last_modified: str  # ISO format datetime string
    is_new_table: bool


class ChangesData(TypedDict):
    """Type definition for the complete changes data structure"""
    timestamp: str  # ISO format datetime string
    previous_snapshot: Union[str, None]
    changes: Dict[str, TableChangeData]
    summary: Dict[str, int]


@dataclass(frozen=True)
class SchemaSnapshot:
    timestamp: datetime
    tables: Dict[str, Set[str]]  # table_ref -> set of columns

    def diff(self, other: 'SchemaSnapshot') -> Dict[str, TableChanges]:
        """Compare two snapshots and return changes"""
        pass


@dataclass(frozen=True)
class ClassificationResult:
    column_name: str
    privacy_category: str
    semantic_category: str
    confidence_score: float
    sample_size: int


@dataclass(frozen=True)
class TableClassification:
    table_reference: str
    classifications: List[ClassificationResult]
    execution_time: float
    timestamp: datetime


@dataclass(frozen=True)
class AlterTableCommand:
    table_reference: str
    column_modifications: Dict[str, Dict[str, str]]
    sql_statement: str
