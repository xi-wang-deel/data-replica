-- hris_triggers.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly'],
    persist_docs={"relation": true, "columns":true}
    )
}}

with final as (
    select
        t.hris_triggers_id,
        tt.trigger_type_id as hris_trigger_type_id,
        tt.name as trigger_name,
        tt.description as trigger_description,
        tt.firing_rule,
        tt.display_name as trigger_display_name,
        tt.parameters,
        t.hris_workflow_id,
        t.next_step_id,
        t.assigned_event,
        t.offset_direction,
        t.repeat_interval,
        t.date_offset,
        t.is_fully_defined
    from
        {{ ref('stg_deel_public__hris_triggers') }} as t
        left join
            {{ ref('stg_deel_public__hris_trigger_types') }} as tt
            on
                t.hris_trigger_type_id = tt.trigger_type_id
)

select * from final
