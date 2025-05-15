-- stg_deel_ops_workbench__task_configurations.sql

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
        array_contains('ESCALATED'::variant, sla_pause_statuses) as is_sla_paused_by_escalated_status,
        array_contains('ON_HOLD'::variant, sla_pause_statuses) as is_sla_paused_by_on_hold_status,
        (array_size(sla_pause_statuses) = 0) as is_sla_paused_by_status_change,

        -- Dates
        -- Timestamps
        created_at as task_config_created_at,
        updated_at as task_config_updated_at,
        _fivetran_synced as fivetran_synced_at,

        -- Semi-structured data
        sla_start_statuses,
        sla_pause_statuses

    from {{ source('deel_ops_workbench', 'task_configurations') }}
    where _fivetran_deleted = false

)

select *
from final
