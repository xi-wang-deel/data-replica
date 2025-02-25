-- stg_deel_ats__features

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
        id as features_id,

        -- IDs

        -- Strings
        slug,
        label,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'features') }}
    where _fivetran_deleted = false
)

select *
from final
