-- fact_contracts_payroll_calculations.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        unique_key,
        contract_id,
        contract_oid,
        g2n_report_id,
        payroll_event_external_id,
        payroll_legal_entity_id,
        organization_id,

        -- Strings
        employee_name,
        compensation_currency,
        payroll_legal_entity_name,
        payroll_legal_entity_country_code,
        payroll_event_type,
        experience_type,

        -- Numerics
        base_salary,
        gross_pay,
        net_pay,
        employer_cost,
        employer_contribution,
        employer_other_liabilities,
        funding_amount,
        eor_ops_severance_payout,
        total_severance_pay,
        eor_ops_vacation_accrual_payout,
        not_paid_through_deel,
        paid_through_deel,

        -- Dates
        cycle_start_date,
        cycle_end_date

    from {{ ref('int_g2n_items_grouped_by_contracts') }}
)

select *
from final
