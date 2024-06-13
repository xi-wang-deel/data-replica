-- stg_deel_payroll_control_center__payroll_tracking_cycles.sql

{{ config(
    materialized = 'view',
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
        is_done,
        is_live_for_event,

        -- Dates
        cycle_start,
        cycle_end,

        -- Timestamps
        started_at,
        completed_at,
        created_at,
        updated_at,
        pay_date

        -- Semi-structured data

    from {{ source('deel_payroll_control_center', 'payroll_tracking_cycles') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_entity_id('legal_entity_id') }}
)

select *
from final
