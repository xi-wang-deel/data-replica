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
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_peo', 'peo_prospects') }}
    where _fivetran_deleted = false
)

select *
from final
