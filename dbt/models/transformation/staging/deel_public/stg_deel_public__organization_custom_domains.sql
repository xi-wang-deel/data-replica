{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

select
    -- Primary Key
    dbt_scd_id,

    -- Foreign Keys
    id::text as custom_domain_id,
    organizationid as organization_id,

    -- Strings
    hostname as host_name,
    login,
    case
        when settings:saml2 is not null
            then 'saml'
        else settings:type::string
    end as sso_type,

    -- Numerics
    -- Booleans
    free as is_domain_free,

    -- Dates
    -- Timestamps
    createdat as created_at,
    updatedat as updated_at,
    dbt_valid_from,
    dbt_valid_to

    -- Semi-structured data
from
    {{ ref('deel_public__organization_custom_domains_snapshot') }}
