-- int_eor_country_data.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with one_off_payment_buffer as (
    select
        country as country_code,
        max(one_off_payment_buffer) as one_off_payment_buffer,
        --new On-demand payroll SLAs: same for each country
        max(odp_payroll_processing_sla) as odp_payroll_processing_sla,
        max(odp_payment_processing_sla) as odp_payment_processing_sla,
        max(odp_payment_settlement_sla) as odp_payment_settlement_sla
    from {{ ref('stg_deel_public_eor__eors') }}
    group by all
),

final as (
    select

        -- Primary Key
        cd.country_data_id,

        -- Strings
        cd.country_code,
        sd.country_owner_email,
        cd.hiring_guide_country_name,
        cd.expected_registration_date_rule_type,
        cd.definite_contract,
        cd.adjustments_information_box,
        cd.holidays_rollover_type,
        cd.supported_foreign_currencies,

        -- Numerics
        cd.standard_day_work_hours,
        cd.max_day_work_hours,
        cd.standard_week_work_days,
        cd.max_week_work_days,
        cd.min_sick_days,
        cd.max_sick_days,
        cd.min_probation,
        cd.max_probation,
        cd.insurance_fee,
        cd.onboarding_time_frame,
        cd.min_holiday,
        cd.max_holidays_yearly_rollover,
        cd.min_salary,
        cd.max_salary,
        sd.start_date_buffer,
        cd.expected_registration_date_offset_in_days,
        cd.min_part_time_probation,
        cd.max_part_time_probation,
        cd.vat_percentage,
        cd.min_part_time_holiday,
        cd.maximum_limitation,
        cd.min_part_time_holiday_type,
        sd.compliance_docs as compliance_docs_review_lead_time,
        sd.additional_info as additional_info_review_lead_time,
        sd.sign_contract as ea_signing_lead_time,
        sd.disable_tax_info_review as has_tax_info_review_disabled,
        pb.one_off_payment_buffer,
        pb.odp_payroll_processing_sla,
        pb.odp_payment_processing_sla,
        pb.odp_payment_settlement_sla,
        cd.life_insurance_fee_usd,
        cd.healthcare_fee_usd,
        cd.pension_fee_usd,
        cd.meal_voucher_fee_usd,

        -- Booleans
        cd.is_change_request_limited_to_vacations,
        cd.is_active,
        cd.is_reduction_allowed,
        cd.is_foreign_currency_allowed as is_fx_currency_allowed,
        cd.is_ea_wet_ink_signature_required,
        sd.same_month_payment,
        cd.is_incentive_plan_allowed,

        -- Timestamps
        cd.created_at,
        cd.updated_at

    from
        {{ ref('stg_deel_public__eor_country_data') }} as cd
        left join {{ ref('stg_deel_public__employee_onboarding_steps_durations') }} as sd
            on cd.country_code = sd.country
        left join one_off_payment_buffer as pb
            on cd.country_code = pb.country_code
)

select *
from final
