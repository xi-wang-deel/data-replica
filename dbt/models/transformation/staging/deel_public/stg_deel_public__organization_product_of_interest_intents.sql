-- stg_deel_public__organization_product_of_interest_intents

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as product_of_interest_intent_id,
        -- IDs
        organization_id,

        -- Strings
        intent_value,
        product,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        updated_at

    from {{ source('deel_public_stream', 'organization_product_of_interest_intents') }}
    where "_meta/op" != 'd'
)

select *
from final
