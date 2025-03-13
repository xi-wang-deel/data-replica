-- int_pdh_daily.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub_new', 'weekly_full_refresh'],
    incremental_strategy='delete+insert',
    on_schema_change = 'fail',
    transient = false,
    snowflake_warehouse = 'TRANSFORMING_S',
) }}

{% set pdh_features = [
'api_requests',
'background_checks',
'bgc_deel_basic',
'bgc_deel_basic_plus',
'bgc_deel_international',
'bgc_deel_international_plus',
'bgc_request_credential_verification',
'bgc_request_criminal_record_check',
'bgc_request_education_verification',
'bgc_request_employment_verification',
'bgc_request_international_criminal_record_check',
'bgc_request_softcheck',
'bgc_request_us_criminal_record_check_tier_1',
'bgc_request_us_criminal_record_check_tier_3',
'client_balances',
'client_late_payment_fee',
'client_payment_automated_billing',
'client_payment_automated_payments',
'client_payment_billing_credits',
'client_payment_netx_fee',
'client_payment_prefunding',
'client_w_pull_payment_method',
'client_w_push_payment_method',
'cmod_contracts',
'contracts_ai_sow',
'contracts_approval_policies',
'contracts_hofy_equipment',
'contracts_ic_health_insurance',
'contracts_invoicing_policies',
'contracts_multiple_signatories_adoption',
'contracts_multiple_signatories_enablement',
'contracts_provided_equipment',
'contracts_travel_insurance',
'contracts_wework',
'deel_advance',
'deel_ai',
'deel_card',
'deel_engage_adoption',
'deel_engage_enabled',
'deel_hr_custom_fields',
'deel_hr_custom_reports',
'deel_hr_dashboards',
'deel_hr_direct_employee_logins',
'deel_hr_direct_employee_offboarding',
'deel_hr_direct_employee_onboarding',
'deel_hr_features_discovery',
'deel_hr_mass_editing',
'deel_hr_org_chart_adoption',
'deel_hr_org_chart_relationships',
'deel_hr_org_chart_usage',
'deel_hr_org_structure_adoption',
'deel_hr_org_structure_usage',
'deel_hr_setup',
'deel_hr_time_off',
'deel_hr_time_off_usage',
'deel_hr_time_tracking',
'deel_hr_workflows_adoption',
'deel_hr_workflows_engagement',
'documents_engagement',
'early_withdrawals',
'eor_benefits',
'eor_benefits_healthcare',
'eor_benefits_life_insurance',
'eor_benefits_meal_voucher',
'eor_benefits_mental_health',
'eor_benefits_pension',
'eor_bulk_cost_calculator',
'eor_contracts',
'eor_cost_calculator',
'eor_custom_employee_agreements',
'eor_early_invoicing',
'eor_equity_service',
'eor_expenses',
'eor_hourly_contracts',
'eor_mobility_contracts',
'eor_offboarding_cost_calculator',
'eor_onboarding_ai_passport_validation',
'eor_onboarding_job_templates',
'eor_onboarding_quote_automation',
'eor_own_entity_calculator',
'eor_termination_documents_signed_in_platform_client',
'eor_termination_documents_signed_in_platform_employee',
'eor_time_off_request',
'equity_grants',
'gp_contracts',
'gp_expenses',
'hris_contracts',
'ic_contracts',
'ic_shielded_contracts',
'integrations_accounting',
'integrations_ats',
'integrations_calendar',
'integrations_company_communications',
'integrations_equity',
'integrations_expense_management',
'integrations_hris',
'integrations_internal',
'integrations_sso',
'mass_line_item_uploads',
'misclassification_assessment',
'peo_autopayroll',
'peo_contracts',
'roles',
'total_contracts',
] %}

with unioned as (
    {% for feature in pdh_features %}
        {% set model = 'int_pdh_feature_' ~ feature %}

        select *
        from {{ ref(model) }}

        {% if is_incremental() %} --noqa
            where reporting_date >= (
                select coalesce(max(reporting_date), '2015-01-01')
                from {{ this }}
                where feature_name = '{{ feature }}'
            ) --noqa
        {% endif %} --noqa

        {% if not loop.last %}
            union all
        {% endif %}

    {% endfor %}
)

select *
from unioned
