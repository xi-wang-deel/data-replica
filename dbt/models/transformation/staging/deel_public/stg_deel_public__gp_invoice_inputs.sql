-- stg_deel_public__gp_invoice_inputs.sql
{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as gp_invoice_inputs_id,
        legal_entity_id,
        public_id,
        global_payroll_monthly_fees_id,
        payroll_event_id,
        invoice_id,
        updated_by,

        -- Strings
        funding_amount_currency,
        status,
        reason_for_changes,
        payroll_event_type,

        -- Numerics
        medical_visits,
        total_employees,
        advance_payments
            as work_visas,
        employee_agreements,
        new_reports_and_modifications,
        meal_vouchers,
        starters,
        leavers,
        new_branch_creation_assistances,
        china_declarations,
        funding_amount,
        custom_items,
        global_re_runs,
        non_automated_lodgements,
        bank_accounts_opened,
        electronic_safe_payslips,
        legal_control_assistance_hours,
        exceptional_matters_hours,

        -- Booleans
        has_setup_entity_fee,

        -- Dates
        invoice_issue_date,
        cycle_start_date,
        cycle_end_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        payroll_change_reasons

    from {{ source('deel_public_stream', 'gp_invoice_inputs') }}
    where
        "_meta/op" != 'd'
)

select *
from final
