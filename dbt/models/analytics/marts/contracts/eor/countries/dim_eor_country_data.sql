-- dim_eor_country_data.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select

        -- Primary Key
        country_data_id,

        -- Strings
        country_code,
        country_owner_email,
        hiring_guide_country_name,
        expected_registration_date_rule_type,
        definite_contract,
        adjustments_information_box,
        holidays_rollover_type,
        supported_foreign_currencies,

        -- Numerics
        standard_day_work_hours,
        max_day_work_hours,
        standard_week_work_days,
        max_week_work_days,
        min_sick_days,
        max_sick_days,
        min_probation,
        max_probation,
        insurance_fee,
        onboarding_time_frame,
        min_holiday,
        max_holidays_yearly_rollover,
        min_salary,
        max_salary,
        start_date_buffer,
        expected_registration_date_offset_in_days,
        min_part_time_probation,
        max_part_time_probation,
        vat_percentage,
        min_part_time_holiday,
        maximum_limitation,
        min_part_time_holiday_type,
        compliance_docs_review_lead_time,
        additional_info_review_lead_time,
        ea_signing_lead_time,
        one_off_payment_buffer,
        odp_payroll_processing_sla,
        odp_payment_processing_sla,
        odp_payment_settlement_sla,
        life_insurance_fee_usd,
        healthcare_fee_usd,
        pension_fee_usd,
        meal_voucher_fee_usd,

        -- Booleans
        is_change_request_limited_to_vacations,
        is_active,
        is_reduction_allowed,
        is_fx_currency_allowed,
        is_ea_wet_ink_signature_required,
        same_month_payment,
        is_incentive_plan_allowed,
        has_tax_info_review_disabled,

        -- Timestamps
        created_at,
        updated_at

    from
        {{ ref('int_eor_country_data') }}
)

select *
from final
