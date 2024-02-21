-- stg_deel_integrations__integrations_base.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['hourly']
  )
}}

-- irrelevant partner-built integrations
{% set irrelevant_apps = 
    'ipad hris', 'abc app', 'apideckapp2', 'rainy october', 'personal type app',
    'local - easop', 'rocket hr', 'ted//khizar', 'tresio (next)',
    'july 26 | org', 'july 4 org | full scope', 'jan 10'
%}

with integrations as (

    select *
    from {{ source('deel_integrations', 'integrations_base') }}
    where _fivetran_deleted = false

    -- excluding irrelevant apps
    and (
        not (lower(trim(name)) like any ('%demo%', '%dev%', '%test%', '%debug%', '%staging%', '%qa%'))
        and lower(trim(name)) not in {{ irrelevant_apps }}
    )

),

final as (

    select
        -- IDs
        integrations.id as integration_base_id,

        -- partner built integrations don't have unique integration_id, hence creating SK
        iff(
            integrations.built_by = 'PARTNER',
            {{ dbt_utils.generate_surrogate_key(['integrations.id', 'integrations.integration_id']) }},
            integrations.integration_id
        ) as integration_id,
        integrations.organization_id as organization_uuid,

        -- Strings
        lower(trim(integrations.name)) as integration_name,
        coalesce(categories.integration_category, 'unknown') as integration_category,
        lower(integrations.built_by) as integration_built_by,

        -- Booleans
        integrations.activated_at is not null as is_activated,

        -- Timestamps
        cast(integrations.created_at as timestamp) as integration_created_at,
        cast(integrations.connected_at as timestamp) as integration_connected_at,
        cast(integrations.activated_at as timestamp) as integration_activated_at,
        cast(integrations.deleted_at as timestamp) as integration_deleted_at,
        cast(integrations._fivetran_synced as timestamp) as fivetran_synced_at

    from integrations
        left join {{ ref('integration_categories') }} as categories on lower(integrations.name) = categories.integration_name

)

select * from final
