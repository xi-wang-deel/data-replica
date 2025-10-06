-- stg_deel_payroll_control_center__task_overdue_justifications.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_control_center',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as overdue_justifications_id,
        tracking_cycle_id,
        null as tracking_task_id,

        -- Strings
        reason,
        ticket_link,
        eta,
        justification,

        -- Booleans

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_payroll_control_center_stream', 'task_overdue_justifications') }}
    where
        "_meta/op" != 'd'
)

select *
from final
