-- int_numbers_features_validation.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    enabled = false
  )
}}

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
    {% for feature, column_name in numbers_features_columns.items() %}
        select
            '{{ feature }}' as feature,
            'int_organization_gd_features (new version)' as model,
            percentile_disc(0.5) within group (order by {{ column_name }}) as percentile_50,
            percentile_disc(0.75) within group (order by {{ column_name }}) as percentile_75,
            percentile_disc(0.9) within group (order by {{ column_name }}) as percentile_90,
            percentile_disc(0.95) within group (order by {{ column_name }}) as percentile_95,
            percentile_disc(0.99) within group (order by {{ column_name }}) as percentile_99
        from {{ ref('int_organization_gd_features') }}
        union all
        select
            '{{ feature }}' as feature,
            'int_gd_product_hub (current version)' as model,
            percentile_disc(0.5) within group (order by {{ column_name }}) as percentile_50,
            percentile_disc(0.75) within group (order by {{ column_name }}) as percentile_75,
            percentile_disc(0.9) within group (order by {{ column_name }}) as percentile_90,
            percentile_disc(0.95) within group (order by {{ column_name }}) as percentile_95,
            percentile_disc(0.99) within group (order by {{ column_name }}) as percentile_99
        from {{ ref('int_gd_product_hub') }}
        {% if not loop.last %} union all {% endif %}
    {% endfor %}

)

select
    {{ dbt_utils.generate_surrogate_key(['feature', 'model']) }} as unique_key,
    *
from unioned
