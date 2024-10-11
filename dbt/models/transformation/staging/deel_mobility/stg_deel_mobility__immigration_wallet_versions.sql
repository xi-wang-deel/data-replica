-- stg_deel_mobility__immigration_wallet_versions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as immigration_wallet_version_id,
        immigration_wallet_id,
        document_type_id,
        case_id,
        document_id,
        organization_id,



        -- Strings
        lower(sponsored_by) as sponsored_by,

        -- Numerics

        -- Booleans
        has_expiration,
        is_visible_to_applicant,
        is_visible_to_client,

        -- Dates
        expiry_date::date as expiry_date,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility', 'immigration_wallet_versions') }}
    where
        _fivetran_deleted = false
)

select *
from final
