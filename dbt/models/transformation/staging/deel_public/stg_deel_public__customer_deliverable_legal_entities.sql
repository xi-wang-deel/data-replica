-- stg_deel_public__customer_deliverable_legal_entities.sql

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
        {{ dbt_utils.generate_surrogate_key(['deliverable_id' , 'legal_entity_id']) }} as unique_key,
        deliverable_id,
        legal_entity_id,

        -- Strings

        -- Booleans

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'customer_deliverable_legal_entities') }}
    where
        "_meta/op" != 'd'
        and {{ filter_out_test_entity_id('legal_entity_id') }}
)

select *
from final
