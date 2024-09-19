-- database_model_details.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily']
) }}

with final as (
    select
        unique_key,
        table_id,
        table_db_source,
        table_schema_source,
        table_name_source,
        table_schema_snowflake,
        table_name_snowflake,
        column_name,
        data_type,
        source_comment,
        is_sensitive
    from {{ ref('int_database_model_details') }}
)

select *
from final
