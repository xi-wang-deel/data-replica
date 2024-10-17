-- stg_deel_public__hris_triggers.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'hris_triggers_id',
    tags = ['hourly', 'hris_triggers']
) }}


with final as (
    select
        -- ids
        id as hris_triggers_id,
        hris_trigger_type_id,
        hris_workflow_id,
        next_step_id,

        -- strings
        offset_units,
        assigned_event,
        offset_direction,
        trigger_condition['displayName']::varchar as display_name,
        case
            when trigger_condition['selectedConditionScheme'] = 'DATA_CHANGE' then 'Data Changes Dropdown'
            when trigger_condition['selectedConditionScheme'] = 'DATE_OFFSET' then 'On <fieldname>'
            when trigger_condition['selectedConditionScheme'] = 'DATA_MATCH' then 'Field Matches Condition'
            else 'Unknown Condition'
        end as condition_mapping,

        -- numerics
        repeat_interval,
        date_offset,

        -- booleans
        is_fully_defined,

        -- timestamps
        _fivetran_synced

    from {{ source('deel_public', 'hris_triggers') }}
    where _fivetran_deleted = false
)

select * from final
