-- stg_deel_public__equity_enabled_profiles.sql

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
        id as equity_enabled_profile_id,
        public_id,
        hris_profile_id,
        organization_id,

        -- Strings
        enabled_as_type,

        --Booleans
        enabled as is_enabled,

        -- Timestamps
        enabled_at,
        disabled_at,
        created_at,
        updated_at

    from {{ source('deel_public', 'equity_enabled_profiles') }}
    where
        _fivetran_deleted = false
)

select *
from final
