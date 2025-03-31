-- stg_deel_public__ytd_batches.sql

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
        id::string as batch_id,
        organization_id,
        entity_id,
        template_id,

        -- Strings
        name as batch_name,
        description,
        country,
        status,

        -- Numerics
        created_by as created_by_user_id,

        -- Booleans

        -- Dates
        created_at,
        updated_at,

        -- Timestamps

        -- Semi-structured data
        final_data

    from {{ source('deel_public', 'ytd_batches') }}
    where
        _fivetran_deleted = false
)

select *
from final
