-- dim_eor_country_data.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        cd.country_data_id,
        cd.country_code,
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
        sd.country_owner_email,
        cd.hiring_guide_country_name,
        cd.min_holiday,
        cd.max_holidays_yearly_rollover,
        cd.min_salary,
        cd.max_salary,
        sd.start_date_buffer,
        cd.expected_registration_date_rule_type,
        cd.expected_registration_date_offset_in_days,
        cd.min_part_time_probation,
        cd.max_part_time_probation,
        cd.vat_percentage,
        cd.min_part_time_holiday,
        cd.maximum_limitation,
        cd.min_part_time_holiday_type,
        cd.definite_contract,
        cd.adjustments_information_box,
        cd.is_change_request_limited_to_vacations,
        cd.holidays_rollover_type,
        cd.is_active,
        cd.is_reduction_allowed,
        cd.is_foreign_currency_allowed as is_fx_currency_allowed,
        cd.is_ea_wet_ink_signature_required,
        cd.created_at,
        cd.updated_at,
        sd.compliance_docs as compliance_docs_review_lead_time,
        sd.additional_info as additional_info_review_lead_time,
        sd.sign_contract as ea_signing_lead_time,
        sd.same_month_payment
    from
        {{ ref('stg_deel_public__eor_country_data') }} as cd
        left join {{ ref('stg_deel_public__employee_onboarding_steps_durations') }} as sd
            on sd.country = cd.country_code
)

select *
from final
