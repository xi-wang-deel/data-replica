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
        base_salary,
        net_salary,
        employee_name,
        employer_contribution,
        employer_cost,
        gross_pay,
        net_pay,
        paid_through_deel,
        not_paid_through_deel,
        total_severance_pay,
        eor_ops_current_paycycle_base_salary,
        eor_ops_severance_payout,
        eor_ops_net_salary,
        eor_ops_vacation_accrual_payout,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('stg_deel_public__g2n_report_items') }}
)

select *
from final
