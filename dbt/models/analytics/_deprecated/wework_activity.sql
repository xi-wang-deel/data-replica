{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['wework', 'hourly'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        unique_key,
        wework_id,
        contract_id,
        organization_id,

        -- Strings

        -- Numerics

        -- Booleans
        is_month_last_day_or_now,

        -- Dates
        date,

        -- Timestamps
        created_at,
        activated_at,
        cancelled_at

        -- Semi-structured data

    from {{ ref('int_wework_activity') }}
)

select *
from final
