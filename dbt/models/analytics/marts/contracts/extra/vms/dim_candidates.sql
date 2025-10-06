-- dim_candidates.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['hourly'],
) }}

with final as (
    select *
    from {{ ref('int_candidates') }}
)

select *
from final
