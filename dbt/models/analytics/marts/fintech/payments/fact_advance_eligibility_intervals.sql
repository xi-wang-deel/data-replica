-- fact_advance_eligibility_intervals.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly', 'fintech']
) }}

with final as (
    select
        -- IDs
        eligibility_check_id,
        contractor_id,
        contract_id,

        -- Strings
        client_name,
        contract_type,
        current_payment_cycle_length,
        max_payment_cycle_length_threshold,

        -- Numerics
        payments_count,
        min_payments_threshold,

        -- Booleans
        has_eligible_cycle_length,
        has_payment_continuity,
        is_eligible_contract_type,
        is_not_pending_termination,
        is_eligible_organization,
        is_contract_eligible_for_advance,
        is_kyc_verified,

        -- Dates

        -- Timestamps
        contract_end_at,
        created_at,
        validity_start_at,
        validity_end_at,
        last_checked_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data
    from {{ ref('stg_deel_public__advance_eligibility_intervals') }}
)

select *
from final
