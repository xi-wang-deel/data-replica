-- nda_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        nda_id,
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
        activated_at

        -- Semi-structured data

    from {{ ref('int_nda_activity') }}
)

select *
from final
