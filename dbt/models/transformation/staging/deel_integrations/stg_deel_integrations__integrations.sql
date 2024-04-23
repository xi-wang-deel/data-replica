-- stg_deel_integrations__integrations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['hourly']
  )
}}

with final as (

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
        _fivetran_deleted as is_fivetran_deleted,

        -- Timestamps
        created_at as integration_created_at,
        updated_at as integration_updated_at,
        iff(is_active = true, created_at, null) as integration_activated_at,
        iff(is_fivetran_deleted = true, _fivetran_synced, null) as integration_deleted_at,  -- used as proxy since source table doesn't have deleted_at
        _fivetran_synced as fivetran_synced_at

    from {{ source('deel_integrations', 'integrations') }}

)

select * from final
