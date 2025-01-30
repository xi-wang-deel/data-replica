-- dim_gp_pricing.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with user_last_profile as (
    select
        user_id,
        name as creator_name,
        email as creator_email
    from {{ ref('int_profile') }}
    qualify row_number() over (partition by user_id order by last_login desc) = 1
    -- this qualify selects 1 profile per user_id, selecting the record with the most recent last_login timestamp
),

final as (
    select
        -- IDs
        p.unique_key,
        p.pricing_id,
        p.creator_id,
        p.legal_entity_id,

        -- Strings
        p.fee_type,
        p.type,
        p.pricing_plan_name,
        p.breakpoint_sequence,
        p.lower_bound_contracts_count,
        p.upper_bound_contracts_count,
        p.currency,
        up.creator_name,
        up.creator_email,

        -- Numerics
        p.minimum_monthly_fee,
        p.platform_fee_discount,
        p.funding_fee,
        p.off_cycle_fee_per_employee,
        p.payroll_connect_fee_per_employee,
        p.eoy_report_fee_per_employee,
        p.setup_entity_fee_flat,
        p.off_cycle_fee_flat,
        p.payroll_connect_fee_min_flat,
        p.reports_fee_per_hour,
        p.payroll_connect_setup_entity_fee_flat,
        p.global_rerun_fee_flat,
        p.assistance_creating_branch_fee_per_branch,
        p.meal_voucher_fee_per_employee,
        p.assistance_legal_control_fee_per_hour,
        p.assistance_opening_bank_account_fee_per_account,
        p.employee_agreement_fee_per_contract,
        p.exceptional_matters_fee_per_hour,
        p.advance_repayment_fee_per_employee,
        p.medical_visit_fee_per_employee,
        p.electronic_safe_payslips_fee_per_employee,
        p.non_automated_lodgement_fee_per_employee,
        p.china_iit_declaration_fee_per_declaration,
        p.work_visa_fee_per_visa,
        p.pricing_plan_fee,
        p.salary_fee,
        p.warranty_amount,
        p.fee_starter,
        p.fee_leaver,
        p.platform_fee,
        p.employee_service_fee,
        p.software_fee,
        p.fee_per_country,

        -- Booleans
        p.is_new_pricing,
        p.is_standard,

        -- Dates
        -- Timestamps
        p.created_at

    from {{ ref('int_gp_pricing') }} as p
        left join user_last_profile as up
            on p.creator_id = up.user_id
)

select *
from final
