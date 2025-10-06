-- stg_deel_employment__payroll_report_preferences.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as preference_id,
        payroll_legal_entity_id,
        payroll_settings_id,

        -- Strings
        type,

        -- Numerics

        -- Booleans
        is_active,
        allow_custom,

        -- Dates
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Timestamps

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'payroll_report_preferences') }}
    where "_meta/op" != 'd'
)

select *
from final
