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
        null::number as invoice_cycle_id,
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
        try_to_number(allowance::varchar) as allowance,
        try_to_number(annual_salary::varchar) as annual_salary,
        try_to_number(bonus::varchar) as bonus,
        try_to_number(employee_pension_contribution::varchar) as employee_pension_contribution,
        try_to_number(employer_contributions::varchar) as employer_contributions,
        try_to_number(expense::varchar) as expense,
        try_to_number(health_allowance::varchar) as health_allowance,
        try_to_number(health_benefit::varchar) as health_benefit,
        health_insurance_dependents,
        try_to_number(net_payment::varchar) as net_payment,
        try_to_number(off_cycle::varchar) as off_cycle,
        try_to_number(pay_period_salary::varchar) as pay_period_salary,
        try_to_number(pension::varchar) as pension,
        try_to_number(severance_amount::varchar) as severance_amount,
        try_to_number(severance_payout::varchar) as severance_payout,
        try_to_number(severance_time_amount::varchar) as severance_time_amount,
        try_to_number(signing_bonus::varchar) as signing_bonus,
        try_to_number(vacation_accrual_payout::varchar) as vacation_accrual_payout,
        vacation_allowance,
        vacation_days_taken,

        -- Booleans
        new_employee,
        salary_change,
        start_date_change,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        contract_end_date::timestamp_tz as contract_end_date,
        created_at::timestamp_tz as created_at,
        employee_start_date,
        null::timestamp_tz as invoice_cycle_end,
        null::timestamp_tz as invoice_cycle_start,
        pay_cycle_end::timestamp_tz as pay_cycle_end,
        pay_cycle_start::timestamp_tz as pay_cycle_start,
        pay_date_end,
        pay_date_start,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

    from {{ source('deel_public_stream', 'payroll_report_rows') }}
    where "_meta/op" != 'd'
)

select *
from final
