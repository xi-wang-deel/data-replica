-- stg_deel_payroll_control_center__payroll_tracking_phases.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_control_center',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        id as pcc_payroll_tracking_phase_id,
        payroll_tracking_id,
        template_id,

        -- Strings
        state,
        phase_alias,

        -- Numerics
        "ORDER" as phase_order,

        -- Booleans
        is_done,

        -- Dates
        -- Timestamps
        started_at,
        completed_at,
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_control_center', 'payroll_tracking_phases') }}
    where _fivetran_deleted = false
)

select *
from final
