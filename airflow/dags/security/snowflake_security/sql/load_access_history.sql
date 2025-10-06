{% from 'vars.jinja' import warehouse_, access_history_table, run_id with context %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set access_history_table = access_history_table | default("placeholder") %}
{% set run_id = run_id | default("placeholder") %}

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
    tbl.query_id,
    tbl.query_start_time,
    tbl.user_name,
    tbl.direct_objects_accessed,
    tbl.base_objects_accessed,
    tbl.objects_modified,
    tbl.object_modified_by_ddl,
    tbl.policies_referenced,
    '{{ run_id }}' as run_id,
    current_timestamp as run_timestamp
from snowflake.account_usage.access_history as tbl
where
    tbl.query_start_time > (
        select max(query_start_time)
        from {{ access_history_table }}
    )
    and not exists (
        select 1
        from {{ access_history_table }} as inner_tbl
        where
            inner_tbl.run_timestamp > current_date - 7
            and query_id = tbl.query_id
    );
