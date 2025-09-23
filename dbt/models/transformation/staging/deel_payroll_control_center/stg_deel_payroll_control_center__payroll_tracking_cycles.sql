-- stg_deel_payroll_control_center__payroll_tracking_cycles.sql

{{ config(
    materialized = 'table',
    schema = 'deel_payroll_control_center',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        id as pcc_payroll_tracking_cycles_id,
        legal_entity_id,
        cycle_id,
        payroll_settings_id,
        payroll_calendar_id,
        icp_id,

        -- Strings
        legal_entity_name,
        legal_entity_country,
        experience_type,
        cycle_type,
        cycle_state,
        payment_method,
        cycle_category,
        cyclecurrentversion as cycle_current_version,

        -- Numerics
        -- Booleans
        is_new,
        null as is_done,
        is_live_for_event,
        is_active,

        -- Dates
        cycle_start::timestamp_tz as cycle_start,
        cycle_end::timestamp_tz as cycle_end,

        -- Timestamps
        null::timestamp_tz as started_at,
        null::timestamp_tz as completed_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        pay_date::timestamp_tz as pay_date

        -- Semi-structured data

    from {{ source('deel_payroll_control_center_stream', 'payroll_tracking_cycles') }}
    where
        "_meta/op" != 'd'
        and {{ filter_out_test_entity_id('legal_entity_id') }}
    qualify row_number() over (partition by cycle_id order by updated_at desc) = 1
)

select *
from final
