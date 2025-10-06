--lifecycle_evergreen_targets

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['daily']
) }}

with final as (
    select * from {{ ref('int_lifecycle_evergreen_targets') }}
)

select * from final
