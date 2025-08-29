-- stg_deel_public__icp_countries.sql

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
        id as icp_country_id,
        icp_id,

        -- Numerics
        -- Booleans
        field_mapping_required,

        --String
        country,

        -- Timestamps
        created_at,
        updated_at


    from {{ source('deel_public', 'icp_countries') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
