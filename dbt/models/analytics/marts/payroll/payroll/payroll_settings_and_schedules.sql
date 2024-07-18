-- payroll_settings_and_schedules

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'payroll_settings_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with payroll_schedules as (
    select
        epsch.payroll_settings_id,
        listagg(epsch.lock_day_in_month, ',') within group (order by epsch.lock_day_in_month) as lock_days_in_month,
        listagg(epsch.pay_day_in_month, ',') within group (order by epsch.pay_day_in_month) as pay_days_in_month
    from {{ ref('stg_deel_employment__payroll_schedules') }} as epsch
    group by 1
),

final as (
    select
        -- IDs
        pset.payroll_settings_id,
        pset.icp_id,
        pset.payroll_legal_entity_id,

        -- Strings
        pset.experience_type,
        pset.cycle_type,
        psch.lock_days_in_month,
        psch.pay_days_in_month,

        -- Numerics

        -- Booleans
        pset.has_embedded_payroll_enabled,
        pset.is_payroll_entity_setting_active,

        -- Dates

        -- Timestamps
        pset.created_at,
        pset.updated_at

        -- Semi-structured data

    from {{ ref('stg_deel_employment__payroll_settings') }} as pset
        left join payroll_schedules as psch
            on pset.payroll_settings_id = psch.payroll_settings_id
)

select *
from final
