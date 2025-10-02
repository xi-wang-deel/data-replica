-- dim_hris_profiles.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'hris_profile_id',
    tags = ['daily', 'core']
  )
}}

with final as (
    select
        -- IDs
        hris_profile_id,
        organization_id,
        hris_profile_oid,
        user_id,
        address_id,
        slack_user_id,
        external_id,

        -- Strings
        first_name,
        middle_name,
        last_name,
        country,
        state,
        email,
        work_email,
        nationality,
        eor_equity_enabled_as_type,
        missclassification_status,
        misclassification_assessment_result,
        app_experience,
        active_direct_reports,
        equity_onboarding_source,
        direct_reports_count,
        direct_reports_with_active_contracts_count,

        -- Booleans
        is_hris_profile_active,
        has_active_eor_contract,
        has_multiple_active_eor_contracts,
        has_active_non_eor_contracts,
        has_active_contracts_from_multiple_countries,
        is_hris_profile_equity_eligible,
        is_hris_profile_eor_equity_enabled,
        has_approved_master_equity_grant,
        is_hris_profile_misclass_assesment_eligible as class_assesment_eligible,
        has_misclassification_assessment,
        is_app_experience_lightweight,
        has_ic_health_insurance,
        has_active_direct_reports,
        has_active_manager,
        is_department_filled,

        -- Dates
        date_of_birth,
        start_date,

        -- Timestamps
        equity_enabled_at,
        equity_disabled_at,
        created_at,
        updated_at
    from {{ ref('int_hris_profiles') }}
)

select *
from final
