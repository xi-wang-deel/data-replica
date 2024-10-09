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
        action_at,
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_control_center', 'cycle_activity') }}
    where _fivetran_deleted = false
)

select *
from final
