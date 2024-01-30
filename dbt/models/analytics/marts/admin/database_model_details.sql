-- database_model_details.sql

{{ config(
    materialized = 'table',
    schema = 'admin',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily']
) }}

with final as (
    select
        unique_key,
        table_id,
        table_db,
        table_schema,
        table_name,
        column_name,
        data_type,
        comment
    from {{ ref('int_database_model_details') }}
)

select *
from final
