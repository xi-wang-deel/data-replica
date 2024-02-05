-- stg_deel_integrations__integrations_base.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['hourly']
  )
}}

with integrations as (

    select *
    from {{ source('deel_integrations', 'integrations_base') }}
    where _fivetran_deleted = false

),

final as (

    select
        -- IDs
        integrations.id as integration_base_id,
        integrations.integration_id,
        integrations.organization_id as organization_uuid,

        -- Strings
        lower(integrations.name) as integration_name,
        coalesce(categories.integration_category, 'unknown') as integration_category,
        lower(integrations.built_by) as integration_built_by,

        -- Booleans
        integrations.activated_at is not null as is_activated,

        -- Timestamps
        integrations.created_at::timestamp as integration_created_at,
        integrations.connected_at::timestamp as integration_connected_at,
        integrations.activated_at::timestamp as integration_activated_at,
        integrations.deleted_at::timestamp as integration_deleted_at,
        integrations._fivetran_synced::timestamp as fivetran_synced_at

    from integrations
        left join {{ ref('integration_categories') }} as categories on lower(integrations.name) = categories.integration_name

)

select * from final
