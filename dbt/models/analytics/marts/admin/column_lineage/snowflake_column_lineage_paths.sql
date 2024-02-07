-- snowflake_column_lineage_paths.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['daily']
) }}

with final as (
    select
        node,
        table_reference,
        column_name,
        paths,
        is_sensitive
    from {{ ref('int_snowflake_column_lineage_paths') }}
)

select *
from final
