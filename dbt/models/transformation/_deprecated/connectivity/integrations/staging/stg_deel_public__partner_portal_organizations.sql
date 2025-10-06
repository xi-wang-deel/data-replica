-- stg_deel_public__partner_portal_organizations

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily'],
    enabled = false
  )
}}

with final as (

    select
        -- IDs
        id as partner_portal_relationship_id,
        partner_organization_id,
        client_organization_id,
        profile_id as client_profile_id,
        user_id as client_user_id,
        created_by_user_id as partnership_created_by_user_id,

        -- Strings
        partner_type,

        -- Numerics
        -- Booleans
        client_organization_id is null as is_partner_portal_enabled,
        -- Dates
        -- Timestamps
        case when client_organization_id is null then created_at end as partner_portal_enabled_at,
        created_at,
        updated_at


    from {{ source('deel_public', 'partner_portal_organizations') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_org_id('partner_organization_id') }}

)

select *
from final
