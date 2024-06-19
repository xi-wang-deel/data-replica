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
        due_at,
        completed_at,
        created_at,
        updated_at,


        -- Semi-structured data
        meta

    from {{ source('deel_payroll_control_center', 'payroll_tracking_tasks') }}
    where
        _fivetran_deleted = false
)

select *
from final
