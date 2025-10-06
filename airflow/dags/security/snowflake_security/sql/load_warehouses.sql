{% from 'vars.jinja' import warehouse_, warehouse_table, warehouse_active_view, run_id with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set warehouse_table = warehouse_table | default("placeholder") %}
{% set warehouse_active_view = warehouse_active_view | default("placeholder") %}
{% set run_id = run_id | default("placeholder") %}

use role monitoring;
use warehouse {{ warehouse_ }};

show warehouses;

insert into {{ warehouse_table }}
(
    name,
    state,
    type,
    size,
    min_cluster_count,
    max_cluster_count,
    started_clusters,
    running,
    queued,
    is_default,
    is_current,
    auto_suspend,
    auto_resume,
    available,
    provisioning,
    quiescing,
    other,
    created_on,
    resumed_on,
    updated_on,
    owner,
    comment,
    enable_query_acceleration,
    query_acceleration_max_scale_factor,
    resource_monitor,
    actives,
    pendings,
    failed,
    suspended,
    uuid,
    run_id,
    run_timestamp
)
select
    "name",
    "state",
    "type",
    "size",
    "min_cluster_count",
    "max_cluster_count",
    "started_clusters",
    "running",
    "queued",
    "is_default",
    "is_current",
    "auto_suspend",
    "auto_resume",
    "available",
    "provisioning",
    "quiescing",
    "other",
    "created_on",
    "resumed_on",
    "updated_on",
    "owner",
    "comment",
    "enable_query_acceleration",
    "query_acceleration_max_scale_factor",
    "resource_monitor",
    "actives",
    "pendings",
    "failed",
    "suspended",
    "uuid",
    '{{ run_id }}' as run_id,
    current_timestamp
from table(result_scan(last_query_id()));


select name as "name"
from {{ warehouse_active_view }};