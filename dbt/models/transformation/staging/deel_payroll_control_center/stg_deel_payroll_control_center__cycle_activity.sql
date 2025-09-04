-- stg_deel_payroll_control_center__cycle_activity.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_control_center',
    tags = ['hourly']
) }}



with final as (
    select
        -- IDs
        id as cycle_activity_id,
        tracking_cycle_id,
        action_by as action_by_id,

        -- Strings
        reason,

        -- Numerics
        -- Booleans
        is_active,

        -- Dates

        -- Timestamps
        action_at::timestamp_tz as action_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_control_center_stream', 'cycle_activity') }}
    where "_meta/op" != 'd'
)

select *
from final
