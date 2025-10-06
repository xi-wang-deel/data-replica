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
        null::number as standard_day_work_hours,
        try_to_number(max_day_work_hours::varchar) as max_day_work_hours,
        null::number as standard_week_work_days,
        try_to_number(max_week_work_days::varchar) as max_week_work_days,
        try_to_number(min_sick_days::varchar) as min_sick_days,
        try_to_number(max_sick_days::varchar) as max_sick_days,
        min_probation,
        max_probation,
        try_to_number(insurance_fee::varchar) as insurance_fee,
        try_to_number(onboarding_time_frame::varchar) as onboarding_time_frame,
        null::varchar as country_owner_email,
        hiring_guide_country_name,
        try_to_number(min_holiday::varchar) as min_holiday,
        null::number as max_holidays_yearly_rollover,
        try_to_number(min_salary::varchar) as min_salary,
        try_to_number(max_salary::varchar) as max_salary,
        null::number as start_date_buffer,
        expected_registration_date_rule_type,
        expected_registration_date_offset_in_days,
        min_part_time_probation,
        max_part_time_probation,
        try_to_number(vat_percentage::varchar) as vat_percentage,
        try_to_number(min_part_time_holiday::varchar) as min_part_time_holiday,
        maximum_limitation,
        min_part_time_holiday_type,
        definite_contract,
        adjustments_information_box,
        null::boolean as is_change_request_limited_to_vacations,
        null::varchar as holidays_rollover_type,
        is_ea_wet_ink_signature_required,
        is_active,
        is_reduction_allowed,
        is_foreign_currency_allowed,
        supported_foreign_currencies,
        try_to_number(foreign_currency_management_fee_usd::varchar) as foreign_currency_management_fee_usd,
        try_to_number(life_insurance_fee_usd::varchar) as life_insurance_fee_usd,
        try_to_number(healthcare_fee_usd::varchar) as healthcare_fee_usd,
        try_to_number(pension_fee_usd::varchar) as pension_fee_usd,
        try_to_number(meal_voucher_fee_usd::varchar) as meal_voucher_fee_usd,
        is_foreign_currency_management_fee_required,
        case
            when incentive_plan = 'ALLOWED' then true
            when incentive_plan = 'NOT_ALLOWED' then false
        end as is_incentive_plan_allowed,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'eor_country_data') }}
    where "_meta/op" != 'd'
)

select *
from final
