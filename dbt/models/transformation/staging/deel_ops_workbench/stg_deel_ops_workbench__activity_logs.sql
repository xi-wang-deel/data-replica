-- stg_deel_ops_workbench__activity_logs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_ops_workbench',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as activity_logs_id,
        actor_id as ops_users_id,
        affected_entity['id']::text as affected_entity_id,

        -- Strings
        activity_log_type,
        affected_entity['type']::text as affected_entity_type,
        -- don't show PII user names
        iff(affected_entity_type = 'OpsUser', null, affected_entity_name) as affected_entity_name,
        -- some records have these old and new values equal to [ null], however, the element isn't actually "null"
        -- from Snowflake's perspective and gives an error. This change casts to a string and checks the string
        -- representation to decide what logic to go with
        iff(old_value::text = '[null]', null, array_to_string(old_value, ',')) as old_values,
        iff(new_value::text = '[null]', null, array_to_string(new_value, ',')) as new_values,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at

        -- Semi-structured data
    from {{ source('deel_ops_workbench', 'activity_logs') }}
    where _fivetran_deleted = false
)

select *
from final
