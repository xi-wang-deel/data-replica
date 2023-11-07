-- snowflake_table_usage.sql

{{ config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['daily'],
) }}

with table_spine as (
    select *
    from {{ ref('stg_snowflake_public__information_schema') }}
),

query_history_parse as (
    select
        query_id,
        get_table_references(query_object) as query_history_by_table
        -- Python UDF Snowflake function see dbt/macros/udfs/create_f_get_table_references.sql
    from {{ ref('stg_snowflake_security_monitoring__query_history_archive') }}
    {% if is_incremental() %}
    where start_time > (select max(query_time) from {{ this }}) --noqa
    {% endif %}
),

flattened_query_history as (
    select
        value['query_id']::string as query_id, --noqa
        value['user_name']::string as user_name, --noqa
        value['start_time']::string as query_time, --noqa
        value['table_name']::string as reference, --noqa
        split_part(value['table_name']::string, '.', 1) as db, --noqa
        split_part(value['table_name']::string, '.', 2) as schema, --noqa
        split_part(value['table_name']::string, '.', 3) as table_name --noqa
    from
        query_history_parse,
        lateral flatten(input => query_history_by_table, recursive => true, mode => 'array') --noqa
),

final as (
    -- this will parse out query history by table and inner join to the table_spine
    select
        ts.db,
        ts.table_schema,
        ts.table_name,
        fqh.query_id,
        fqh.user_name,
        fqh.query_time
    from
        flattened_query_history as fqh
        inner join table_spine as ts
            on fqh.reference = ts.reference
)

select *
from final
