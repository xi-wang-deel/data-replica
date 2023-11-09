{% from 'vars.jinja' import warehouse_, access_history_table with context %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set access_history_table = access_history_table | default("placeholder") %}

use role monitoring;
use warehouse {{ warehouse_ }};

insert into {{ access_history_table }}
(
    query_id,
    query_start_time,
    user_name,
    direct_objects_accessed,
    base_objects_accessed,
    objects_modified,
    object_modified_by_ddl,
    policies_referenced,
    run_id,
    run_timestamp
)
select
    query_id,
    query_start_time,
    user_name,
    direct_objects_accessed,
    base_objects_accessed,
    objects_modified,
    object_modified_by_ddl,
    policies_referenced,
    'AIRFLOW' as run_id,
    current_timestamp as run_timestamp
from snowflake.account_usage.access_history
where
    query_start_time > (
        select max(query_start_time) from {{ access_history_table }}
    );
