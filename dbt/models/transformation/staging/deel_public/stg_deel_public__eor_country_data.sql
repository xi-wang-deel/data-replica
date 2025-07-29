-- stg_deel_public__eor_country_data.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'country_data_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as country_data_id,
        country as country_code,
        standard_work_days_hours as standard_day_work_hours,
        max_day_work_hours,
        standard_work_week_days as standard_week_work_days,
        max_week_work_days,
        min_sick_days,
        max_sick_days,
        min_probation,
        max_probation,
        insurance_fee,
        onboarding_time_frame,
        country_owner_email,
        hiring_guide_country_name,
        min_holiday,
        max_holidays_yearly_rollover,
        min_salary,
        max_salary,
        start_date_buffer,
        expected_registration_date_rule_type,
        expected_registration_date_offset_in_days,
        min_part_time_probation,
        max_part_time_probation,
        vat_percentage,
        min_part_time_holiday,
        maximum_limitation,
        min_part_time_holiday_type,
        definite_contract,
        adjustments_information_box,
        is_change_request_limited_to_vacations,
        holidays_rollover_type,
        is_ea_wet_ink_signature_required,
        is_active,
        is_reduction_allowed,
        is_foreign_currency_allowed,
        supported_foreign_currencies,
        foreign_currency_management_fee_usd,
        life_insurance_fee_usd,
        healthcare_fee_usd,
        pension_fee_usd,
        meal_voucher_fee_usd,
        is_foreign_currency_management_fee_required,
        case
            when incentive_plan = 'ALLOWED' then true
            when incentive_plan = 'NOT_ALLOWED' then false
        end as is_incentive_plan_allowed,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'eor_country_data') }}
    where _fivetran_deleted = false
)

select *
from final
