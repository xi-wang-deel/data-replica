-- snowflake_sensitive_table_usage.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with final as (

    select
        unique_key,
        query_id,
        user_name,
        user_name_raw,
        user_email,
        query_start_time,
        reference,
        db,
        table_schema,
        table_name,
        is_looker_query,
        is_sensitive
    from {{ ref('snowflake_table_usage') }}
    where
        is_sensitive
        and is_human_user

)

select *
from final
