-- stg_deel_public__equity_grant_profiles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as equity_grant_profile_id,
        public_id,
        hris_profile_id,
        organization_id,
        contract_id,

        -- String
        onboarding_source,
        onboarding_status,

        -- Booleans
        archived as is_archived,

        -- Timestamps
        archived_at,
        created_at,
        updated_at

    from {{ source('deel_public', 'equity_grant_profiles') }}
    where
        _fivetran_deleted = false
)

select *
from final
