-- int_pdh_daily.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub', 'weekly_full_refresh'],
    incremental_strategy='delete+insert',
    on_schema_change = 'fail',
    transient = false,
    snowflake_warehouse = 'TRANSFORMING_S',
) }}

{% set pdh_features = [
'api_requests',
'background_checks',
'background_checks_types',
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
'deel_ats_enablement',
'deel_ats_adoption',
'deel_engage_adoption',
'deel_engage_enabled',
'deel_engage_activation',
'deel_engage_modules_enablement',
'deel_hr_custom_fields',
'deel_hr_custom_reports',
'deel_hr_dashboards',
'deel_hr_direct_employee_logins',
'deel_hr_direct_employee_offboarding',
'deel_hr_direct_employee_onboarding',
'deel_hr_features_discovery',
'deel_hr_mass_editing',
'deel_hr_org_chart_adoption',
'deel_hr_org_chart_usage',
'deel_hr_org_structure_adoption',
'deel_hr_org_structure_usage',
'deel_hr',
'deel_hr_time_off',
'deel_hr_time_off_usage',
'deel_hr_time_tracking',
'deel_hr_workflows_adoption',
'deel_hr_workflows_engagement',
'deel_it',
'deel_it_configurations',
'deel_hr_plugins',
'deel_hr_de_contract_edits',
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
'eor_offboarding_tools_adoption',
'eor_offboarding_assistant_adoption',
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
'integrations',
'mass_line_item_uploads',
'misclassification_assessment',
'peo_autopayroll',
'peo_contracts',
'roles',
'total_contracts',
'engagement_stakeholder_seniority_finance',
'engagement_stakeholder_seniority_hr',
'deel_advocate',
'earned_wage_access',
'verification_certn',
'verifications_i9',
'offboarding_custom_terminations',
'offboarding_termination_letters',
'onboarding_mass_onboarding',
'onboarding_custom_onboarding',
'compliance_cdd',
'documents_custom_documents',
'documents_client_secure_vault',
'documents_worker_secure_vault',
'documents_entity_documents',
'mobile_app',
'mobile_app_workers',
'mobile_app_clients',
'mobile_app_mfa',
'auth_app_2fa',
'hiring_insight_tool_usage',
'deel_talent'
] %}

{% set pdh_products = [
'sales_deel_eor',
'sales_deel_contractor',
'sales_deel_global_payroll',
'sales_deel_local_payroll',
'sales_deel_us_payroll',
'sales_deel_peo',
'sales_deel_cor',
'sales_deel_premium',
'sales_deel_gp_treasury_services',
'sales_deel_payroll_connect',
'sales_deel_immigration',
'sales_entity_setup',
'sales_equity_consulting',
'sales_managed_hr',
'sales_consulting_services',
'sales_deel_engage',
'sales_deel_compensation',
'sales_deel_workforce_planning',
'sales_deel_ats',
'sales_global_device_lifecycle_mgmt',
'sales_endpoint_protection',
'sales_mobile_device_management',
'sales_access_identity_management'
] %}

with max_reporting_dates as (
    select
        feature_name,
        max(reporting_date) as max_reporting_date
    from {{ this }}
    group by feature_name
),

unioned as (
    -- Include int_pdh_feature_ models
    {% for feature in pdh_features %}
        {% set model_feature = 'int_pdh_feature_' ~ feature %}
        select mf.*
        from {{ ref(model_feature) }} as mf
        {% if is_incremental() %}
            left join max_reporting_dates as mrd
                on mrd.feature_name = '{{ feature }}'
        where mf.reporting_date >= coalesce(mrd.max_reporting_date, '2015-01-01')
        {% endif %}
        {% if not loop.last or pdh_products | length > 0 %}
            union all
        {% endif %}
    {% endfor %}

    -- Include int_pdh_product_ models
    {% for product in pdh_products %}
        {% set model_product = 'int_pdh_product_' ~ product %}
        select mp.*
        from {{ ref(model_product) }} as mp
        {% if is_incremental() %}
            left join max_reporting_dates as mrd
                on mrd.feature_name = '{{ product }}'
        where mp.reporting_date >= coalesce(mrd.max_reporting_date, '2015-01-01')
        {% endif %}
        {% if not loop.last %}
            union all
        {% endif %}
    {% endfor %}
)

select *
from unioned
