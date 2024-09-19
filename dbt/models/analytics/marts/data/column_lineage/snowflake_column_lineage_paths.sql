-- snowflake_column_lineage_paths.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with final as (
    select
        column_reference,
        node,
        table_reference,
        column_name,
        paths,
        source_nodes,
        sensitive_source_nodes,
        source_tables,
        is_sensitive
    from {{ ref('int_snowflake_column_lineage_paths') }}
)

select *
from final
