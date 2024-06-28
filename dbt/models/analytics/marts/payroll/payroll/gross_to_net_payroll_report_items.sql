-- gross_to_net_payroll_report_items.sql

{{
  config(
    materialized = 'table',
    unique_key = 'g2n_report_item_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        g2n_report_item_id,
        g2n_report_id,
        contract_id,
        contract_oid,

        -- Strings
        employee_name,

        -- Numerics
        base_salary,
        gross_pay,
        net_pay,
        employee_bonuses_and_allowances,
        employee_income_tax,
        employee_deductions_and_taxes,
        employer_contribution,
        employer_total_liabilities,
        funding_amount,
        paid_through_deel,
        not_paid_through_deel,
        total_severance_pay,
        eor_ops_severance_payout,
        eor_ops_vacation_accrual_payout,

        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('int_g2n_report_items_flattened') }}
    where deleted_at is null
)

select *
from final
