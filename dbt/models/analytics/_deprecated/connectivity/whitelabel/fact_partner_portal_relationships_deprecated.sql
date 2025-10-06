-- fact_partner_portal_relationships_deprecated

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily'],
    enabled = false
) }}

with final as (

    select
        -- IDs
        partner_portal_relationship_id,
        partner_organization_id,
        client_organization_id,
        client_profile_id,
        client_user_id,
        partnership_created_by_user_id,

        -- Strings
        partner_type,

        -- Numerics
        case
            when client_organization_id is not null then
                count(distinct client_organization_id) over (partition by partner_organization_id)
        end as total_clients_managed_by_partner,
        case
            when client_organization_id is not null then
                count(distinct partner_organization_id) over (partition by client_organization_id)
        end as total_partners_per_client,

        -- Booleans
        is_partner_portal_enabled,

        -- Timestamps
        partner_portal_enabled_at,
        -- Earliest time this client-partner relationship was created
        case
            when client_organization_id is not null
                then min(created_at) over (partition by partner_organization_id, client_organization_id)
        end as first_partnership_created_at,
        created_at,
        updated_at

    from {{ ref('stg_deel_public__partner_portal_organizations') }}

)

select *
from final
