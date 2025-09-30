-- reconciliation_g2n_payroll

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        g2n_report_id,
        client_legal_entity_id,
        -- Strings
        legal_entity_name,
        transaction_subsidiary_name,
        country_code,
        country_name,
        data_source,
        -- Numerics
        gross_pay,
        er_contribution,
        ee_contribution,
        sc_amount_net_payroll_liability,
        sc_amount_payroll_contributions_liability,
        sc_amount_er_contributions_pl,
        sc_amount_gross_salary_pl,
        sc_amount_other,
        to_deduct_balancing_figure_net_payroll,
        to_deduct_balancing_figure_payroll_contributions,
        sc_running_total_net_payroll_liability,
        sc_running_total_payroll_contributions_liability,
        lag_sc_running_total_net_payroll_liability,
        lag_sc_running_total_payroll_contributions_liability,
        -- Booleans
        -- Dates
        report_month
        -- Timestamps
        -- Semi-structured data
    from {{ ref('int_netsuite_reconciliation_g2n_payroll') }}
)

select *
from final
