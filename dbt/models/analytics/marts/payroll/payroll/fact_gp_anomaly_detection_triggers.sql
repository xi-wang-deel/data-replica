-- fact_gp_anomaly_detection_triggers.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'hris_triggers_id',
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        ht.hris_triggers_id,
        ht.hris_trigger_type_id,
        ht.hris_workflow_id,
        hw.organization_id,

        -- Strings
        ht.offset_units,
        ht.offset_direction,
        ht.trigger_description,
        ht.trigger_field,
        ht.trigger_type,
        ht.repeat_interval,

        -- Booleans
        ht.is_fully_defined,

        -- Timestamps
        hw.last_triggered_at,
        hw.next_trigger_at

    from {{ ref('stg_deel_public__hris_triggers') }} as ht
        inner join {{ ref('stg_deel_public__hris_workflows') }} as hw
            on ht.hris_workflow_id = hw.hris_workflow_id
    where
    -- type_id 11 and 12 correspond to the trigger types associated with the anomaly detection feature
        hris_trigger_type_id in (11, 12)
        and hw.archived_at is null
        and hw.is_active = true
)

select *
from final
