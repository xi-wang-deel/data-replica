-- stg_deel_mobility__document_types.sql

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
        id as document_type_id,

        -- Strings
        name as document_type_name,
        country_code as country,
        array_to_string(support_type, ',') as support_type,
        estimated_timeline,
        validity,
        fee_currency,

        -- Numerics
        fee,

        -- Booleans
        is_available_to_sponsor,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced,

        -- Semi-structured data
        requirements

    from {{ source('deel_mobility', 'document_types') }}
    where
        _fivetran_deleted = false
)

select *
from final
