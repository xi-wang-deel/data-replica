-- stg_deel_integrations__integrations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['hourly']
  )
}}

with source as (
    select
        * exclude (settings),
        parse_json(settings) as settings
    from {{ source('deel_integrations_stream', 'integrations') }}
),

final as (

    select
        -- IDs
        id as integration_id,
        public_id as integration_uuid,
        schema_id as integration_schema_id,
        organization_id,

        -- Booleans
        is_active,
        is_test,
        settings:notificationsPlugin:events is not null and settings:notificationsPlugin:events != '{}' as is_notification_plugin_enabled,
        coalesce(settings:ssoPlugin:isEnabled::boolean, false) as is_sso_plugin_enabled,
        "_meta/op" = 'd' as is_fivetran_deleted,

        -- Timestamps
        created_at::timestamp_tz as integration_created_at,
        updated_at::timestamp_tz as integration_updated_at,
        iff(is_active = true, created_at::timestamp_tz, null) as integration_activated_at,
        iff("_meta/op" = 'd', _record_merged_at::timestamp_tz, null) as integration_deleted_at,  -- used as proxy since source table doesn't have deleted_at
        _record_merged_at::timestamp_tz as fivetran_synced_at

    from source

)

select * from final
