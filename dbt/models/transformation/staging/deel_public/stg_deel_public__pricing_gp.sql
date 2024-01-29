-- stg_deel_public__pricing_gp.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id::int as pricing_gp_id,
        pricing_id::int as pricing_id,

        -- Strings
        currency,
        replace(treasury_fee['key'], '"')::string as treasury_fee_key,
        replace(treasury_fee['type'], '"')::string as treasury_fee_type,

        -- Numerics
        replace(treasury_fee['price'], '"')::decimal(15, 2) as treasury_fee_price,
        minimum_monthly_fee,
        platform_fee_discount,
        funding_fee,
        off_cycle_fee_per_employee,
        payroll_connect_fee_per_employee,
        eoy_report_fee_per_employee,
        setup_entity_fee_flat,
        off_cycle_fee_flat,
        payroll_connect_fee_min_flat,
        reports_fee_per_hour,
        payroll_connect_setup_entity_fee_flat,
        global_rerun_fee_flat,
        assistance_creating_branch_fee_per_branch,
        meal_voucher_fee_per_employee,
        assistance_legal_control_fee_per_hour,
        assistance_opening_bank_account_fee_per_account,
        employee_agreement_fee_per_contract,
        exceptional_matters_fee_per_hour,
        advance_repayment_fee_per_employee,
        medical_visit_fee_per_employee,
        electronic_safe_payslips_fee_per_employee,
        non_automated_lodgement_fee_per_employee,
        china_iit_declaration_fee_per_declaration,
        work_visa_fee_per_visa,

        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at,

        -- Semi structured data
        replace(treasury_fee['breakpoints'], '"') as treasury_fee_breakpoints

    from {{ source('deel_public', 'pricing_gp') }}
    where _fivetran_deleted = false

)

select *
from final
