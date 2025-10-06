-- metrics_onboarding__product_org_daily

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = 'unique_key',
    tags = ['daily', 'onboarding']
  )
}}

with final as (
    select
        platform.unique_key,
        platform.organization_id,
        platform.reporting_date,
        platform.primary_product_code,

        -- basic metrics
        -- revenues
        platform.onboarding_services_revenue_usd,
        platform.mobility_revenue_usd,
        platform.background_checks_revenue_usd,

        -- adoption metrics
        platform.count_background_checks,
        platform.active_contracts_with_background_checks,
        platform.pctg_active_contracts_with_background_checks,
        platform.count_registration_submissions,
        platform.count_sv_files,
        platform.count_client_sv_files,
        platform.count_worker_sv_files,
        platform.count_custom_documents,
        platform.count_termination_reasons,
        platform.count_termination_letters,
        platform.count_mobility_cases,
        platform.count_mobility_sponsored_cases,
        platform.count_mobility_non_sponsored_cases,
        platform.count_mobility_visa_cases,
        platform.count_mobility_non_visa_cases,
        platform.count_mobility_completed_cases,
        platform.count_mobility_completed_sponsored_cases,
        platform.count_mobility_completed_non_sponsored_cases,
        platform.count_mobility_completed_visa_cases,
        platform.count_mobility_completed_non_visa_cases,
        platform.count_ndas,
        platform.count_dpas,

        -- rolling metrics
        -- revenues
        platform.total_onboarding_services_revenue_usd,
        platform.total_mobility_revenue_usd,
        platform.total_background_checks_revenue_usd,

        -- adoption metrics
        platform.total_background_checks,
        platform.total_registration_submissions,
        platform.total_sv_files,
        platform.total_client_sv_files,
        platform.total_worker_sv_files,
        platform.total_custom_documents,
        platform.total_termination_reasons,
        platform.total_termination_letters,
        platform.total_mobility_cases,
        platform.total_mobility_sponsored_cases,
        platform.total_mobility_non_sponsored_cases,
        platform.total_mobility_visa_cases,
        platform.total_mobility_non_visa_cases,
        platform.total_mobility_completed_cases,
        platform.total_mobility_completed_sponsored_cases,
        platform.total_mobility_completed_non_sponsored_cases,
        platform.total_mobility_completed_visa_cases,
        platform.total_mobility_completed_non_visa_cases,
        platform.total_ndas,
        platform.total_dpas,

        platform.is_background_checks_adopted,
        platform.is_background_checks_client,
        platform.is_registration_adopted,
        platform.is_sv_files_adopted,
        platform.is_client_sv_files_adopted,
        platform.is_worker_sv_files_adopted,
        platform.is_custom_documents_adopted,
        platform.is_termination_reasons_adopted,
        platform.is_termination_letters_adopted,
        platform.is_mobility_adopted,
        platform.is_nda_adopted,
        platform.is_dpa_adopted

    from
        {{ ref('int_organization_onboarding_daily') }} as platform
)

select *
from final
