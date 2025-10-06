-- stg_deel_integrations__integrations_base.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['bi_daily']
  )
}}

-- irrelevant partner-built integrations
{% set irrelevant_apps = 
    'ipad hris', 'abc app', 'apideckapp2', 'rainy october', 'personal type app',
    'local - easop', 'rocket hr', 'ted//khizar', 'tresio (next)',
    'july 26 | org', 'july 4 org | full scope', 'jan 10', '_june 7', 'jul 30 d',
    'jullyyy 14', 'june 18', 'june 24'
%}

with integrations as (

    select *
    from {{ source('deel_integrations_stream', 'integrations_base') }}
    where "_meta/op" != 'd'

    -- excluding irrelevant apps
    and (
        not (lower(trim(name)) like any ('%demo%', '%dev%', '%test%', '%debug%', '%staging%', '%qa%', '%sandbox%', '%local%'))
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
        case
            when lower(trim(integrations.name)) = 'sap' then 'sap successfactors'
            when lower(trim(integrations.name)) = 'xero_v2' then 'xero'
            else lower(trim(integrations.name))
        end as integration_name,

        coalesce(categories.integration_category, 'unknown') as integration_category,
        case
            when integration_name in ('deel community', 'deel engage') then 'deel'
            else lower(integrations.built_by)
        end as integration_built_by,

        case
            when
                integration_name in ('calendar', 'carta', 'jira', 'jumpcloud', 'googleworkspace', 'open_id', 'saml2', 'microsoft_teams')
                then 'connectors'
            when
                integration_name not in ('calendar', 'carta', 'jira', 'jumpcloud', 'googleworkspace', 'open_id', 'saml2', 'microsoft_teams')
                and integration_built_by = 'deel' then 'strategic integrations'
            when integration_built_by = 'partner' then 'api'
        end as integration_managed_by,
        case integration_managed_by
            when 'connectors' then 'connectors'
            when 'strategic integrations' then 'direct'
            when 'api' then 'partner based'
        end as build_method,


        -- Booleans
        integrations.activated_at is not null as is_activated,

        -- Timestamps
        integrations.created_at::timestamp as integration_created_at,
        integrations.connected_at::timestamp as integration_connected_at,
        integrations.activated_at::timestamp as integration_activated_at,
        integrations.deleted_at::timestamp as integration_deleted_at,
        integrations._record_merged_at::timestamp as fivetran_synced_at

    from integrations
        left join {{ ref('integration_categories') }} as categories on lower(integrations.name) = categories.integration_name

)

select * from final
