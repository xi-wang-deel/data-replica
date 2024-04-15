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
        array_to_string(old_value, ',') as old_values,
        array_to_string(new_value, ',') as new_values,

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
