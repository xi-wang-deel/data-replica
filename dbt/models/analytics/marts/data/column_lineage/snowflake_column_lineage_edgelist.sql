-- snowflake_column_lineage_edgelist.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with final as (

    select distinct
        {{ dbt_utils.generate_surrogate_key(['source_table_reference', 'source_column', 'target_table_reference', 'target_column']) }} as unique_key,
        source,
        target,
        source_table_reference,
        source_column,
        target_table_reference,
        target_column,
        is_sensitive
    from {{ ref('int_snowflake_column_lineage_edgelist') }}

)

select *
from final
