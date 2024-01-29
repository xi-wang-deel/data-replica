-- dim_gp_pricing.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        unique_key,
        pricing_id,
        creator_id,
        legal_entity_id,

        -- Strings
        fee_type,
        type,
        pricing_plan_name,
        breakpoint_sequence,
        contracts_count,
        currency,
        treasury_fee_key,
        treasury_fee_type,

        -- Numerics
        treasury_fee_price,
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
        pricing_plan_fee,
        salary_fee,
        warranty_amount,
        fee_starter,
        fee_leaver,
        fee,

        -- Booleans
        is_standard,

        -- Dates
        -- Timestamps
        created_at,

        -- Semi structured data
        treasury_fee_breakpoints

    from {{ ref('int_gp_pricing') }}
)

select *
from final
