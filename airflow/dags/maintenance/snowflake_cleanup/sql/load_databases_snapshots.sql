{% from 'vars.jinja' import warehouse_, role_,
snowflake_snapshot_databases_tbl,
snowflake_snapshot_databases_view with context %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set snowflake_snapshot_databases_tbl = snowflake_snapshot_databases_tbl | default("placeholder") %}
{% set snowflake_snapshot_databases_view = snowflake_snapshot_databases_view | default("placeholder") %}
{% set role_ = role_ | default("placeholder") %}

use role {{ role_ }};
use warehouse {{ warehouse_ }};
show databases;
insert into
    {{ snowflake_snapshot_databases_tbl }}
    (
        created_on,
        name,
        is_default,
        is_current,
        origin,
        owner,
        COMMENT,
        options,
        retention_time,
        kind,
        budget,
        owner_role_type,
        run_id,
        run_timestamp
    )
select
    "created_on",
    "name",
    "is_default",
    "is_current",
    "origin",
    "owner",
    "comment",
    "options",
    "retention_time",
    "kind",
    "budget",
    "owner_role_type",
    '{{ run_id }}',
    current_timestamp
from
    table(result_scan(last_query_id()));
select
    name
from
    {{ snowflake_snapshot_databases_view }}
where
    name not in ('RAW')
    and name not like 'PR%'
    and name not like 'SAND_%'
    and name not like 'TEST_%'
    and name not like '%_BAK%'
    and name in (
        {{ params.cleanup_dbs |
        join(", ") }}
    );
