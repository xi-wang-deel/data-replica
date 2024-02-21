-- stg_deel_payroll_control_center__tracking_task_actions.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_control_center',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        id as task_action_id,
        task_id,
        user_id,

        -- Strings
        action_type,
        status,
        action_source,

        -- Booleans
        has_event,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_payroll_control_center', 'tracking_task_actions') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
