-- stg_deel_ats__calcom_organizations

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id,
        -- IDs
        calcom_client_id,
        calcom_team_id,
        calcom_organization_id,
        organization_id,
        calcom_google_delegation_credentials_id,

        -- Strings
        encryption_version,
        calcom_secret,
        dwd_type_slug,

        -- Numerics

        -- Booleans
        is_dwd_enabled,

        -- Dates

        -- Timestamps
        updated_at,
        created_at
        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'calcom_organizations') }}
    where "_meta/op" != 'd'
)

select *
from final
