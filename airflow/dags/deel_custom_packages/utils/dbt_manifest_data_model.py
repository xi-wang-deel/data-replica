from typing import Dict, List, Optional, Any, Union
from datetime import datetime
from enum import Enum
from pydantic import BaseModel, field_validator, Field, RootModel


class DbtResourceType(str, Enum):
    model = "model"
    analysis = "analysis"
    test = "test"
    operation = "operation"
    seed = "seed"
    source = "source"
    snapshot = "snapshot"
    group = "group"
    metric = "metric"
    exposure = "exposure"
    semantic_model = "semantic_model"
    saved_query = "saved_query"


class DbtMaterializationType(str, Enum):
    table = "table"
    view = "view"
    incremental = "incremental"
    ephemeral = "ephemeral"
    seed = "seed"
    snapshot = "snapshot"
    test = "test"
    materialized_view = "materialized_view"
    dynamic_table = "dynamic_table"


class NodeDeps(BaseModel):
    nodes: List[str] = Field(default_factory=list)
    macros: List[str] = Field(default_factory=list)


class PersistDocs(BaseModel):
    relation: Optional[bool] = None
    columns: Optional[bool] = None
    analytics: Optional[Union[bool, Dict[str, Any]]] = None


class NodeConfig(BaseModel):
    materialized: Optional[DbtMaterializationType] = None
    tags: List[str] = Field(default_factory=list)
    meta: Dict[str, Any] = Field(default_factory=dict)
    enabled: bool = True
    alias: Optional[str] = None
    schema: Optional[str] = Field(default=None, alias="schema")
    database: Optional[str] = None
    persist_docs: Union[Dict[str, bool], PersistDocs] = Field(default_factory=dict)

    @field_validator('persist_docs', mode='before')
    @classmethod
    def validate_persist_docs(cls, v):
        if isinstance(v, dict):
            return PersistDocs(**v)
        return v


class ColumnInfo(BaseModel):
    name: str
    description: Optional[str] = None
    data_type: Optional[str] = None
    tests: List[str] = Field(default_factory=list)


class Docs(BaseModel):
    name: Optional[str] = None
    original_file_path: Optional[str] = None
    package_name: Optional[str] = None
    path: Optional[str] = None
    resource_type: Optional[str] = None
    unique_id: Optional[str] = None
    show: bool = True
    node_color: Optional[str] = None
    block_contents: Optional[str] = None


class NodePatch(BaseModel):
    name: str
    description: Optional[str] = None
    columns: Dict[str, ColumnInfo] = Field(default_factory=dict)
    meta: Dict[str, Any] = Field(default_factory=dict)
    docs: Optional[Docs] = None


class BaseNode(BaseModel):
    unique_id: str
    package_name: str
    path: str
    original_file_path: str
    name: str
    resource_type: DbtResourceType
    alias: Optional[str] = None
    checksum: Optional[Dict[str, str]] = None  # Made checksum optional
    config: NodeConfig
    tags: List[str] = Field(default_factory=list)
    description: str = ""
    columns: Dict[str, ColumnInfo] = Field(default_factory=dict)
    meta: Dict[str, Any] = Field(default_factory=dict)
    group: Optional[str] = None
    docs: Docs = Field(default_factory=Docs)
    patch_path: Optional[str] = None
    build_path: Optional[str] = None
    deferred: bool = False
    unrendered_config: Dict[str, Any] = Field(default_factory=dict)
    created_at: float
    config_call_dict: Dict[str, Any] = Field(default_factory=dict)


class CompiledNode(BaseNode):
    compiled: bool = True
    compiled_path: Optional[str] = None
    compiled_sql: Optional[str] = None
    extra_ctes_injected: bool = False
    extra_ctes: List[Dict[str, str]] = Field(default_factory=list)
    relation_name: Optional[str] = None


class RefItem(BaseModel):
    name: str
    package: Optional[str] = None
    version: Optional[str] = None


class ParsedNode(CompiledNode):
    depends_on: NodeDeps = Field(default_factory=NodeDeps)
    refs: List[Union[List[str], RefItem]] = Field(default_factory=list)
    sources: List[List[str]] = Field(default_factory=list)
    metrics: List[List[str]] = Field(default_factory=list)
    semantic_models: List[List[str]] = Field(default_factory=list)


class SourceDefinition(BaseNode):
    source_name: str
    source_description: str = ""
    loader: str = ""
    identifier: str
    quoting: Dict[str, Optional[bool]] = Field(default_factory=dict)  # Changed this line
    loaded_at_field: Optional[str] = None
    freshness: Dict[str, Any] = Field(default_factory=dict)
    external: Optional[Dict[str, Any]] = None
    tables: List[Dict[str, Any]] = Field(default_factory=list)
    database: Optional[str] = None
    schema: Optional[str] = None


class Exposure(BaseNode):
    type: str
    owner: Dict[str, str]
    maturity: Optional[str] = "low"
    url: Optional[str] = None
    depends_on: NodeDeps = Field(default_factory=NodeDeps)


class Metric(BaseNode):
    label: str
    calculation_method: str
    expression: str
    timestamp: str
    time_grains: List[str] = Field(default_factory=list)
    dimensions: List[str] = Field(default_factory=list)
    filters: List[Dict[str, str]] = Field(default_factory=list)
    window: Optional[Dict[str, Any]] = None
    model: str


class SemanticModel(BaseNode):
    model: str
    entities: Dict[str, Dict[str, Any]] = Field(default_factory=dict)
    measures: Dict[str, Dict[str, Any]] = Field(default_factory=dict)
    dimensions: Dict[str, Dict[str, Any]] = Field(default_factory=dict)
    defaults: Dict[str, Any] = Field(default_factory=dict)


class SavedQuery(BaseNode):
    query: Dict[str, Any]


class GroupOwner(BaseModel):
    email: Optional[str] = None
    name: str
    slack_group_id: Optional[str] = None


class Group(BaseModel):
    name: str
    original_file_path: str
    owner: GroupOwner
    package_name: str
    path: str
    resource_type: str
    unique_id: str


class GroupMap(RootModel):
    root: Dict[str, List[str]]


class Metadata(BaseModel):
    adapter_type: str
    dbt_schema_version: str
    dbt_version: str
    env: Dict[str, Any] = Field(default_factory=dict)
    generated_at: datetime
    invocation_id: str
    project_id: str
    project_name: str
    send_anonymous_usage_stats: bool
    user_id: Optional[str] = None


class Manifest(BaseModel):
    metadata: Metadata
    nodes: Dict[str, ParsedNode] = Field(default_factory=dict)
    sources: Dict[str, SourceDefinition] = Field(default_factory=dict)
    macros: Dict[str, Any] = Field(default_factory=dict)
    docs: Dict[str, Docs] = Field(default_factory=dict)
    exposures: Dict[str, Exposure] = Field(default_factory=dict)
    metrics: Dict[str, Metric] = Field(default_factory=dict)
    selectors: Dict[str, Any] = Field(default_factory=dict)
    disabled: Union[List[str], Dict[str, Any]] = Field(default_factory=list)
    parent_map: Dict[str, List[str]] = Field(default_factory=dict)
    child_map: Dict[str, List[str]] = Field(default_factory=dict)
    semantic_models: Dict[str, SemanticModel] = Field(default_factory=dict)
    saved_queries: Dict[str, SavedQuery] = Field(default_factory=dict)
    groups: Dict[str, Group] = Field(default_factory=dict)
    group_map: GroupMap = Field(default_factory=lambda: GroupMap(root={}))

    @field_validator("nodes", "sources", "exposures", "metrics", "semantic_models", "saved_queries", "groups")
    @classmethod
    def filter_resources(cls, val):
        return {k: v for k, v in val.items() if v.resource_type in DbtResourceType.__members__.values()}
