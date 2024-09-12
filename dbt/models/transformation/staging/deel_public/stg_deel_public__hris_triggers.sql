-- stg_deel_public__hris_triggers.sql

{{ config(
    materialized = "view",
    schema = "deel_public",
    unique_key = "hris_triggers_id",
    tags = ["hourly", "hris_triggers"]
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
        trigger_condition['displayName']::varchar as display_name,

        -- Numerics
        repeat_interval,
        date_offset,

        -- Booleans
        is_fully_defined,

        -- Timestamps
        _fivetran_synced

    from {{ source('deel_public', 'hris_triggers') }}
    where _fivetran_deleted = false
)

select * from final
