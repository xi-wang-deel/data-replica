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
        tracking_task_id,

        -- Strings
        reason,
        ticket_link,
        eta,
        justification,

        -- Booleans

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_payroll_control_center', 'task_overdue_justifications') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
