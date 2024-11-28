-- stg_deel_ops_workbench__task_configurations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_ops_workbench',
    tags = ['hourly']
  )
}}

with task_configurations as (

    select *
    from {{ source('deel_ops_workbench', 'task_configurations') }}
    where _fivetran_deleted = false

),

final as (

    select
        -- IDs
        config.id as task_configuration_id,
        config.team_id,

        -- Strings
        trim(config.name) as task_type_name,
        {{ nullify('config.description') }} as task_config_description,
        lower(config.creation_type) as task_config_type,
        config.source_type,
        config.slack_channel_to_notify,

        -- Numerics
        config.sla as sla_time_seconds,

        -- Booleans
        config.is_country_dependent as is_country_required,
        config.is_manually_created,
        config.is_sla_excluding_weekends,

        -- Dates
        -- Timestamps
        config.created_at as task_config_created_at,
        config.updated_at as task_config_updated_at,
        config._fivetran_synced as fivetran_synced_at,

        -- Semi-structured data
        config.sla_start_statuses,
        config.sla_pause_statuses

    from task_configurations as config
        left join {{ ref('workbench_source_types') }} as source_types on config.source_type = source_types.source_type
    where source_types.source_type is null  -- exclude irrelevant source types

)

select *
from final
