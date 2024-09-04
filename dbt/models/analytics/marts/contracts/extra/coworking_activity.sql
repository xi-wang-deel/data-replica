-- coworking_activity.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        unique_key,
        coworking_accesses_id,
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

    from {{ ref('int_coworking_activity') }}
)

select *
from final
