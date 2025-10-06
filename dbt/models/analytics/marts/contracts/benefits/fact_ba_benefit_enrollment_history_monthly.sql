-- fact_ba_benefit_enrollment_history_monthly.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'benefits',
    tags = ['daily', 'eor']
) }}

with final as (

    select
        -- Primary Key
        unique_key,

        -- IDs
        ba_contract_benefit_id,
        ba_benefit_provider_id,
        contract_id,
        contract_oid,

        -- Strings
        contract_type,
        status,
        country,
        currency,
        benefit_type,
        benefit_provider_name,

        -- Numerics
        employee_period_contribution,
        client_total_contribution,
        total_period_contribution,
        total_period_contribution_usd,
        premium_percent,
        revenue_share_amount,
        revenue_share_amount_usd,

        -- Booleans
        is_offered,
        is_active,
        is_ben_admin,

        -- Dates
        month,

        -- Timestamps
        enrolled_at,
        contract_end_at

    from {{ ref('int_ba_benefit_enrollment_history_monthly') }}
)

select *
from final
