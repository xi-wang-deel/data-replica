-- dpa_agreement_activity.sql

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
        dpa_agreement_id,
        contract_id,
        organization_id,

        -- Strings
        status,

        -- Numerics

        -- Booleans
        is_month_last_day_or_now,

        -- Dates
        date,

        -- Timestamps
        created_at,
        activated_at,
        updated_at

        -- Semi-structured data

    from {{ ref('int_dpa_agreement_activity') }}
)

select *
from final
