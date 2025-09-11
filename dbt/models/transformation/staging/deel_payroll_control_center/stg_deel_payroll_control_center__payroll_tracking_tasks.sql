-- stg_deel_payroll_control_center__payroll_tracking_tasks.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_control_center',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        id as pcc_task_id,
        completed_by,
        template_id,
        tracking_cycle_id,
        payroll_event_id,

        -- Strings
        state,
        cycle_version,

        -- Numerics
        -- Booleans
        is_required,

        -- Dates
        -- Timestamps
        due_at::timestamp_tz as due_at,
        completed_at::timestamp_tz as completed_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,


        -- Semi-structured data
        parse_json(meta::varchar) as meta

    from {{ source('deel_payroll_control_center_stream', 'payroll_tracking_tasks') }}
    where
        "_meta/op" != 'd'
)

select *
from final
