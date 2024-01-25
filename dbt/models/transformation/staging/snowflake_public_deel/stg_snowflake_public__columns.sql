-- stg_snowflake_public__columns.sql

{{
  config(
    materialized = 'table',
    schema = 'snowflake_public',
    tags = ['daily'],
  )
}}

with final as (
    select
        lower(table_catalog) as table_catalog,
        lower(table_schema) as table_schema,
        lower(table_name) as table_name,
        lower(column_name) as column_name,
        lower(table_catalog) || '.' || lower(table_schema) || '.' || lower(table_name) as table_reference,
        comment,
        length(comment) as comment_length,
        length(comment) > 0 as is_column_described
    from {{ source('analytics_information_schema', 'columns') }}

    union all

    select
        lower(table_catalog) as table_catalog,
        lower(table_schema) as table_schema,
        lower(table_name) as table_name,
        lower(table_catalog) || '.' || lower(table_schema) || '.' || lower(table_name) as table_reference,
        lower(column_name) as column_name,
        comment,
        length(comment) as comment_length,
        length(comment) > 0 as is_column_described
    from {{ source('transformation_information_schema', 'columns') }}
)

select
    {{ dbt_utils.generate_surrogate_key(['table_reference', 'column_name']) }} as unique_key,
    *
from final
