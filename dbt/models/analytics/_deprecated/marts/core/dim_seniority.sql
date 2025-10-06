-- dim_seniority.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform'],
    enabled = false
) }}

with final as (
    select
        seniority_id,
        seniority_level,
        seniority_name,
        is_enabled
    from {{ ref('stg_deel_public__seniority') }}
)

select *
from final
