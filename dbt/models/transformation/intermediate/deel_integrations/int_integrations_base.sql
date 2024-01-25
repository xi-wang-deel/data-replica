-- int_integrations_base.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['hourly']
  )
}}

with integrations as (

    select * from {{ ref('stg_deel_integrations__integrations_base') }}

),

organizations as (

    select
        organization_id::varchar as organization_id,
        organization_uuid
    from {{ ref('stg_deel_public__organizations') }}

),

joined as (

    select
        integrations.*,
        organizations.organization_id
    from integrations
        inner join organizations on integrations.organization_uuid = organizations.organization_uuid

),

final as (

    select
        -- IDs
        integration_base_id,
        integration_id,
        organization_uuid,
        organization_id,

        -- Strings
        integration_name,
        integration_category,
        integration_built_by,

        -- Booleans
        is_activated,
        is_fivetran_deleted,

        -- Timestamps
        integration_created_at,
        integration_connected_at,
        integration_activated_at,
        integration_deleted_at,
        fivetran_synced_at
    from joined

)

select * from final
