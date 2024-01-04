-- stg_deel_payroll_control_center__payroll_tracking_phase_tasks.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_control_center',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        id as pcc_payroll_tracking_phase_task_id,
        payroll_tracking_phase_id,
        template_id,
        assigned_to,
        completed_by,

        -- Strings
        state,

        -- Numerics
        "ORDER" as phase_order,
        cycle_version,

        -- Booleans
        is_current_milestone,
        is_required,

        -- Dates
        due_at,

        -- Timestamps
        started_at,
        completed_at,
        created_at,
        updated_at,

        -- Semi-structured data
        meta as api_call

    from {{ source('deel_payroll_control_center', 'payroll_tracking_phase_tasks') }}
    where _fivetran_deleted = false
)

select *
from final
