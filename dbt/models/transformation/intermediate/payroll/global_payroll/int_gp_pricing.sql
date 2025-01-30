-- int_gp_pricing.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
  )
}}

with gp_pricing as (
    select
        p.pricing_id,
        p.creator_id,
        p.is_standard,
        p.pricing_plan_fee,
        p.fee_type,
        p.salary_fee,
        p.pricing_plan_name,
        p.warranty_amount,
        p.type,
        pa.legal_entity_id,
        p.created_at
    from {{ ref('stg_deel_public__pricing') }} as p
        inner join {{ ref('stg_deel_public__pricing_applied') }} as pa
            on p.pricing_id = pa.pricing_id
    where p.product_type = 'GP'
),

gp_pricing_details as (
    select *
    from {{ ref('stg_deel_public__pricing_gp') }}
),

gp_pricing_breakpoint as (
    select
        pricing_id,
        breakpoint_sequence,
        lead(contracts_count) over (partition by pricing_id order by breakpoint_sequence) as lead_contracts_count,
        (lag(contracts_count) over (partition by pricing_id order by breakpoint_sequence))::int as lag_contracts_count,
        case
            when lead_contracts_count is not null then contracts_count
            else '999999'
        end as upper_bound_contracts_count,
        case
            when breakpoint_sequence = 1 then '0'
            else (lag_contracts_count + 1)::string
        end as lower_bound_contracts_count,
        fee_starter,
        fee_leaver,
        platform_fee
    from {{ ref('stg_deel_public__pricing_breakpoint') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['p.pricing_id', 'pb.breakpoint_sequence']) }} as unique_key,
        p.pricing_id,
        p.creator_id,
        p.legal_entity_id,

        -- Strings
        p.fee_type,
        p.type,
        p.pricing_plan_name,
        pb.breakpoint_sequence,
        pb.lower_bound_contracts_count,
        pb.upper_bound_contracts_count,
        pgp.currency,

        -- Numerics
        pgp.minimum_monthly_fee,
        pgp.platform_fee_discount,
        pgp.funding_fee,
        pgp.off_cycle_fee_per_employee,
        pgp.payroll_connect_fee_per_employee,
        pgp.eoy_report_fee_per_employee,
        pgp.setup_entity_fee_flat,
        pgp.off_cycle_fee_flat,
        pgp.payroll_connect_fee_min_flat,
        pgp.reports_fee_per_hour,
        pgp.payroll_connect_setup_entity_fee_flat,
        pgp.global_rerun_fee_flat,
        pgp.assistance_creating_branch_fee_per_branch,
        pgp.meal_voucher_fee_per_employee,
        pgp.assistance_legal_control_fee_per_hour,
        pgp.assistance_opening_bank_account_fee_per_account,
        pgp.employee_agreement_fee_per_contract,
        pgp.exceptional_matters_fee_per_hour,
        pgp.advance_repayment_fee_per_employee,
        pgp.medical_visit_fee_per_employee,
        pgp.electronic_safe_payslips_fee_per_employee,
        pgp.non_automated_lodgement_fee_per_employee,
        pgp.china_iit_declaration_fee_per_declaration,
        pgp.work_visa_fee_per_visa,
        p.pricing_plan_fee,
        p.salary_fee,
        p.warranty_amount,
        pb.fee_starter,
        pb.fee_leaver,
        pb.platform_fee,
        pgp.employee_service_fee,
        pgp.software_fee,
        pgp.fee_per_country,

        -- Booleans
        pgp.employee_service_fee is not null or pgp.software_fee is not null or pgp.fee_per_country is not null as is_new_pricing,
        p.is_standard,

        -- Dates
        -- Timestamps
        p.created_at

    from gp_pricing as p
        inner join gp_pricing_details as pgp
            on p.pricing_id = pgp.pricing_id
        inner join gp_pricing_breakpoint as pb
            on p.pricing_id = pb.pricing_id
)

select *
from final
