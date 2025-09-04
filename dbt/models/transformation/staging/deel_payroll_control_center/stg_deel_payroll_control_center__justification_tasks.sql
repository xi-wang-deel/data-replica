-- stg_deel_payroll_control_center__justification_tasks.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_control_center',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['justification_id', 'tracking_task_id']) }} as unique_key,
        justification_id,
        tracking_task_id,

        -- Strings
        -- Booleans

        -- Timestamps
        created_at::timestamp_tz as created_at
    from {{ source('deel_payroll_control_center_stream', 'justification_tasks') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
