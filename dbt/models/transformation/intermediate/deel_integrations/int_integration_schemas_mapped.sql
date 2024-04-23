-- int_integration_schemas_mapped.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['hourly']
  )
}}

with integrations as (

    select
        integration_id,
        integration_uuid,
        integration_schema_id,
        organization_id,
        is_active,
        is_notification_plugin_enabled,
        is_sso_plugin_enabled,
        is_fivetran_deleted,
        integration_created_at,
        integration_updated_at,
        integration_activated_at,
        integration_deleted_at
    from {{ ref('stg_deel_integrations__integrations') }}
    where
        true
        and is_test = false

),

schemas as (

    select
        integration_schema_id,
        integration_name,
        integration_type
    from {{ ref('stg_deel_integrations__integration_schemas') }}

),

final as (

    select
        integrations.*,
        schemas.integration_name,
        schemas.integration_type

    from integrations
        inner join schemas on integrations.integration_schema_id = schemas.integration_schema_id

)

select * from final
