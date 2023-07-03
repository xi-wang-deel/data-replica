-- stg_deel_public_eor__payroll_report_rows.sql

{{ config(
    materialized = 'table',
    schema = 'deel_public',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id,
        invoice_cycle_id,
        payroll_id,
        payroll_report_id,

        -- Strings
        admin_contract_url,
        client_company,
        contract_oid,
        detailed_termination_reason,
        employee_country,
        employee_name,
        employment_type,
        employee_state,
        notes,
        payroll_currency,
        platform_contract_url,
        termination_reason,

        -- Numerics
        allowance,
        annual_salary,
        bonus,
        employee_pension_contribution,
        employer_contributions,
        expense,
        health_allowance,
        health_benefit,
        health_insurance_dependents,
        net_payment,
        off_cycle,
        pay_period_salary,
        pension,
        severance_amount,
        severance_payout,
        severance_time_amount,
        signing_bonus,
        vacation_accrual_payout,
        vacation_allowance,
        vacation_days_taken,

        -- Booleans
        new_employee,
        salary_change,
        start_date_change,
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        contract_end_date,
        created_at,
        employee_start_date,
        invoice_cycle_end,
        invoice_cycle_start,
        pay_cycle_end,
        pay_cycle_start,
        pay_date_end,
        pay_date_start,
        updated_at,
        _fivetran_synced

    from {{ source('deel_public', 'payroll_report_rows') }}
    where _fivetran_deleted = false
)

select *
from final
