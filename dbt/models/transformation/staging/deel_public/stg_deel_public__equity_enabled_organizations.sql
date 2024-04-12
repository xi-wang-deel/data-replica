-- stg_deel_public__equity_enabled_organizations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as equity_enabled_organization_id,
        public_id,
        organization_id,

        -- Booleans
        enabled as is_enabled,
        enabled_as_deel_grant as is_enabled_as_deel_grant,
        enabled_as_direct_grant as is_enabled_as_direct_grant,

        -- Dates
        enabled_as_direct_grant_date,
        disabled_as_direct_grant_date,
        enabled_as_deel_grant_date,
        disabled_as_deel_grant_date,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'equity_enabled_organizations') }}
    where
        _fivetran_deleted = false
)

select *
from final
