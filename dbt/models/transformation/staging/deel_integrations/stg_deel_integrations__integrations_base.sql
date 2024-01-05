-- stg_deel_integrations__integrations_base.sql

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
        id as integration_base_id,
        integration_id as integration_uuid,
        organization_id as organization_uuid,

        -- Strings
        lower(name) as integration_name,
        lower(built_by) as integration_built_by,

        -- Booleans
        activated_at is not null as is_activated,
        _fivetran_deleted as is_fivetran_deleted,

        -- Timestamps
        created_at as integration_created_at,
        connected_at as integration_connected_at,
        activated_at as integration_activated_at,
        deleted_at as integration_deleted_at,
        _fivetran_synced as fivetran_synced_at

    from {{ source('deel_integrations', 'integrations_base') }}

)

select * from final
