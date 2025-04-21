-- dim_candidates.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['daily'],
) }}

with final as (
    select *
    from {{ ref('int_candidates') }}
)

select *
from final
