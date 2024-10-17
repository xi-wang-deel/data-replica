-- eor_overlapping_contracts.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (

    select

        -- Primary Key
        unique_key,

        -- IDs
        employee_profile_id,
        first_contract_id,
        first_contract_oid,
        second_contract_id,
        second_contract_oid,

        -- Strings
        first_contract_current_status,
        second_contract_current_status,
        first_contract_country,
        second_contract_country,
        first_contract_hrx_owners,
        second_contract_hrx_owners,
        all_hrx_owners,
        first_contract_resolution_status,
        second_contract_resolution_status,

        -- Numerics
        days_to_resolution_via_termination,
        days_to_resolution,

        -- Booleans
        is_resolved,
        is_termination_in_progress_or_completed,
        is_true_overlap,
        is_proactive_alert,
        is_risk_alert,

        --Timestamps
        resolved_at,
        first_contract_onboarding_start_at,
        second_contract_onboarding_start_at,
        first_contract_sow_signed_at,
        second_contract_sow_signed_at,
        first_contract_countersigned_at,
        second_contract_countersigned_at,
        first_contract_in_progress_at,
        second_contract_in_progress_at,
        first_contract_start_at,
        second_contract_start_at,
        first_contract_out_of_progress_at,
        second_contract_out_of_progress_at,
        soonest_termination_requested_at,
        soonest_contract_end_at,
        first_contract_termination_requested_at,
        first_contract_end_at,
        second_contract_termination_requested_at,
        second_contract_end_at

    from {{ ref('int_eor_overlapping_contracts') }}

)

select *
from final
