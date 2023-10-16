-- stg_deel_public__hris_triggers.sql

{{ config(
    materialized = "view",
    schema = "deel_public",
    tags = ["hourly", "transform"]
) }}


with final as (
    select
        -- IDs
        id as hris_triggers_id,
        hris_trigger_type_id,
        hris_workflow_id,
        next_step_id,

        -- Strings
        offset_units,
        assigned_event,
        offset_direction,

        -- Numerics
        repeat_interval,
        date_offset,

        -- Booleans
        is_fully_defined,

        -- Timestamps
        _fivetran_synced
        -- Semi-structured data
    from {{ source('deel_public', 'hris_triggers') }}
    where _fivetran_deleted = false
)

select *
from final
