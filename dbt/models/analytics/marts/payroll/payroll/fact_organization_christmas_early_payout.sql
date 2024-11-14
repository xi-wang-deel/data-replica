-- fact_organization_christmas_early_payout.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'organization_christmas_early_payout_id',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        organization_christmas_early_payout_id,
        organization_id,
        profile_id,

        -- Strings
        early_payout_adoption_year,

        -- Numerics

        -- Booleans
        is_early_payout_adopted,

        -- Dates

        -- Timestamps
        created_at,
        updated_at


    from {{ ref('stg_deel_public__organization_christmas_early_payout') }}
)

select *
from final
