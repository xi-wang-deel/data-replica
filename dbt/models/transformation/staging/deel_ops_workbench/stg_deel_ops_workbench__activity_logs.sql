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
        iff(affected_entity['type']::text = 'OpsUser', null, affected_entity_name) as affected_entity_name,

        -- Normalize booleans only; pass other values through as-is (string)
        case
            when new_value is null then null
            when lower(regexp_replace(new_value::string, '\\s', '')) in ('true', '[true]') then 'true'
            when lower(regexp_replace(new_value::string, '\\s', '')) in ('false', '[false]') then 'false'
            when lower(regexp_replace(new_value::string, '\\s', '')) in ('null', '[null]') then null
            else new_value::string
        end as new_values,

        case
            when old_value is null then null
            when lower(regexp_replace(old_value::string, '\\s', '')) in ('true', '[true]') then 'true'
            when lower(regexp_replace(old_value::string, '\\s', '')) in ('false', '[false]') then 'false'
            when lower(regexp_replace(old_value::string, '\\s', '')) in ('null', '[null]') then null
            else old_value::string
        end as old_values,

        -- Timestamps
        created_at::timestamp_tz as created_at
    from {{ source('deel_ops_workbench_stream', 'activity_logs') }}
    where "_meta/op" != 'd'

)

select *
from final
