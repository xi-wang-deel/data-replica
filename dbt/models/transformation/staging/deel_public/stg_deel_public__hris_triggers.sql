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
        trigger_condition['TRIGGER_DESCRIPTION']::varchar as trigger_description,
        trigger_condition['field']::varchar as trigger_field,
        trigger_condition['type']::varchar as trigger_type,
        case
            when trigger_condition['selectedConditionScheme'] = 'DATA_CHANGE' then 'Data Changes Dropdown'
            when trigger_condition['selectedConditionScheme'] = 'DATE_OFFSET' then 'On <fieldname>'
            when trigger_condition['selectedConditionScheme'] = 'DATA_MATCH' then 'Field Matches Condition'
            else 'Unknown Condition'
        end as condition_mapping,

        -- numerics
        null::number as repeat_interval,
        date_offset,

        -- booleans
        is_fully_defined,

        -- timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced

    from {{ source('deel_public_stream', 'hris_triggers') }}
    where "_meta/op" != 'd'
)

select * from final
