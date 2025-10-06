-- attribution.sql

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'view',
    tags = ['daily'],
    enabled = False
) }}

with final as (
    select *
    from {{ ref('int_attribution') }}
)

select *
from final
