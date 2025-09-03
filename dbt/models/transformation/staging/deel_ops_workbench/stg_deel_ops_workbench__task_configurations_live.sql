-- stg_deel_ops_workbench__task_configurations_live.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_ops_workbench',
    tags = ['workbench_live']
  )
}}

with final as (

    select
        -- IDs
        id as task_configuration_id,
        team_id,
        jira_request_type_id,
        status_pack_id,

        -- Strings
        trim(name) as task_type_name,
        {{ nullify('description') }} as task_config_description,
        lower(creation_type) as task_config_type,
        source_type,
        slack_channel_to_notify,

        -- Numerics
        sla as sla_time_seconds,

        -- Booleans
        is_country_dependent as is_country_required,
        is_manually_created,
        is_sla_excluding_weekends,
        jira_request_type_id is not null as is_jira_form_mirrored,
        coalesce(is_archived, false) as is_task_config_archived,

        -- Dates
        -- Timestamps
        created_at::timestamp_tz as task_config_created_at,
        updated_at::timestamp_tz as task_config_updated_at,
        flow_published_at::timestamp_tz as fivetran_synced_at

        -- Semi-structured data

    from {{ source('deel_ops_workbench_stream', 'task_configurations_live') }}
    where "_meta/op" != 'd'
)

select *
from final
