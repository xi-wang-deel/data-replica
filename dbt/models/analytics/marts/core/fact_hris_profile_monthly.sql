-- fact_hris_profile_monthly.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['daily', 'core']
) }}

with final as (
    select
        -- Dates
        unique_key,
        month,

        -- IDs
        hris_profile_id,
        organization_id,
        hris_profile_oid,
        user_id,
        address_id,
        slack_user_id,

        -- Strings
        eor_equity_enabled_as_type,
        equity_onboarding_source,

        -- Numbers
        total_number_of_equity_grants,
        number_of_equity_grants_added_on_platform,
        number_of_equity_grants_from_third_party,

        -- Booleans
        is_hris_profile_equity_eligible_on_date,
        is_hris_profile_eor_equity_enabled_on_date,
        has_approved_master_equity_grant_on_date,
        has_active_contract_on_date,
        has_active_eor_contract_on_date,
        has_multiple_active_eor_contracts_on_date,
        has_active_non_eor_contracts_on_date,

        -- Timestamps
        activated_at,
        deactivated_at,
        latest_contract_deactivated_at
    from {{ ref('int_hris_profile_monthly') }}

)

select *
from final
