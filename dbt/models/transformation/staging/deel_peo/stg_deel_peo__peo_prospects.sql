--stg_deel_peo__peo_prospects.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_prospect_id,
        public_id,
        deel_profile_id,
        organization_id,

        -- Strings
        organization_name,
        contact_name,
        contact_email,

        -- Numerics

        -- Booleans
        owned_by_peo_specialist,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_peo_stream', 'peo_prospects') }}
    where "_meta/op" != 'd'
)

select *
from final
