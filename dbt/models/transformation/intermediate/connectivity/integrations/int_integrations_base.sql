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

-- old accounting integrations
accounting as (

    select
        integration_id as old_integration_id,
        integration_uuid
    from {{ ref('stg_deel_accounting__tmp_integrations') }}
    where integration_uuid is not null

),

joined as (

    select
        integrations.*,
        organizations.organization_id,
        accounting.old_integration_id
    from integrations
        inner join organizations on integrations.organization_uuid = organizations.organization_uuid
        left join accounting on integrations.integration_id = accounting.integration_uuid

),

final as (

    select
        -- IDs
        integration_base_id,
        integration_id,
        old_integration_id,  -- old integer id of accounting integrations needed to join resources
        organization_uuid,
        organization_id,

        -- Strings
        integration_name,
        integration_category,
        integration_built_by,
        integration_managed_by,
        build_method,

        -- Booleans
        is_activated,

        -- Timestamps
        integration_created_at,
        integration_connected_at,
        integration_activated_at,
        integration_deleted_at,
        fivetran_synced_at
    from joined

)

select * from final
