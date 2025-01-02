-- -- int_usage_level_validation.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    enabled = false
  )
}}

{% set usage_level_features_columns = {
'background_checks': 'BACKGROUND_CHECK_USAGE_LEVEL',
'client_payment_autopay': 'AUTOPAY_USAGE_LEVEL',
'contracts_provided_equipment': 'EQUIPMENT_USAGE_LEVEL',
'contracts_travel_insurance': 'TRAVEL_INSURANCE_USAGE_LEVEL',
'deel_ai': 'DEEL_AI_USAGE_LEVEL',
'deel_hr_custom_fields': 'CUSTOM_FIELD_USAGE_LEVEL',
'deel_hr_org_chart_relationships': 'ORG_CHART_USAGE_LEVEL',
'deel_hr_setup': 'DEEL_HR_USAGE_LEVEL',
'deel_hr_time_off': 'TIME_OFF_USAGE_LEVEL',
'deel_hr_workflows': 'WORKFLOWS_USAGE_LEVEL',
'documents_engagement': 'DOCUMENTS_USAGE_LEVEL',
'eor_benefits': 'BENEFITS_USAGE_LEVEL',
'eor_expenses': 'EXPENSES_USAGE_LEVEL',
'equity_grants': 'EQUITY_USAGE_LEVEL',
'misclassification_assessment': 'MISCLASSIFICATION_ASSESSMENT_USAGE_LEVEL',
'peo_autopayroll': 'PEO_AUTOPAYROLL_USAGE_LEVEL',
'stakeholder_seniority_hr': 'STAKEHOLDER_SENIORITY_LEVEL_HR_USAGE_LEVEL',
'stakeholder_seniority_finance': 'STAKEHOLDER_SENIORITY_LEVEL_FINANCE_USAGE_LEVEL'
} %}

{% set numbers_features_columns = {
'eor_contracts': 'ACTIVE_EOR_CONTRACTS',
'eor_hourly_contracts': 'ACTIVE_HOURLY_EOR_CONTRACTS',
'eor_mobility_contracts': 'ACTIVE_EOR_CONTRACTS_WITH_MOBILITY',
'gp_contracts': 'ACTIVE_GP_CONTRACTS',
'hris_contracts': 'ACTIVE_HRIS_CONTRACTS',
'ic_contracts': 'ACTIVE_IC_CONTRACTS',
'ic_shielded_contracts': 'ACTIVE_IC_SHIELDED_CONTRACTS',
'integrations_accounting': 'COUNT_ACTIVE_BOOKKEEPING_INTEGRATIONS',
'integrations_ats': 'COUNT_ACTIVE_ATS_INTEGRATIONS',
'integrations_calendar': 'COUNT_ACTIVE_CALENDAR_INTEGRATIONS',
'integrations_company_communications': 'COUNT_ACTIVE_COMPANY_COMMUNICATIONS_INTEGRATIONS',
'integrations_equity': 'COUNT_ACTIVE_EQUITY_INTEGRATIONS',
'integrations_expense_management': 'COUNT_ACTIVE_EXPENSE_MANAGEMENT_INTEGRATIONS',
'integrations_hris': 'COUNT_ACTIVE_HRIS_INTEGRATIONS',
'integrations_sso': 'COUNT_ACTIVE_SSO_INTEGRATIONS',
'peo_contracts': 'ACTIVE_PEO_CONTRACTS',
'total_contracts': 'TOTAL_ACTIVE_CONTRACTS'
} %}




with unioned as (
    {% for feature, column_name in usage_level_features_columns.items() %}
        select
            '{{ feature }}' as feature,
            'int_organization_gd_features (new version)' as model,
            count_if({{ column_name }} = 'adopted') as nb_adopted,
            count_if({{ column_name }} = 'early_adoption') as nb_early_adoption,
            count_if({{ column_name }} = 'no_adoption') as nb_no_adoption
        from {{ ref('int_organization_gd_features') }}
        union all
        select
            '{{ feature }}' as feature,
            'int_gd_product_hub (current version)' as model,
            count_if({{ column_name }} = 'adopted') as nb_adopted,
            count_if({{ column_name }} = 'early_adoption') as nb_early_adoption,
            count_if({{ column_name }} = 'no_adoption') as nb_no_adoption
        from {{ ref('int_gd_product_hub') }}
        {% if not loop.last %} union all {% endif %}
    {% endfor %}

    union all

    {% for feature, column_name in numbers_features_columns.items() %}
        select
            '{{ feature }}' as feature,
            'int_organization_gd_features (new version)' as model,
            count_if({{ column_name }} > 0) as nb_adopted,
            null::int as nb_early_adoption,
            null::int as nb_no_adoption
        from {{ ref('int_organization_gd_features') }}
        union all
        select
            '{{ feature }}' as feature,
            'int_gd_product_hub (current version)' as model,
            count_if({{ column_name }} > 0) as nb_adopted,
            null::int as nb_early_adoption,
            null::int as nb_no_adoption
        from {{ ref('int_gd_product_hub') }}
        {% if not loop.last %} union all {% endif %}
    {% endfor %}

)


select
    {{ dbt_utils.generate_surrogate_key(['feature', 'model']) }} as unique_key,
    *
from unioned
