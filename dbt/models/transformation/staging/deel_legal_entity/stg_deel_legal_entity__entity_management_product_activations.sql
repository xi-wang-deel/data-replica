-- stg_deel_legal_entity__entity_management_product_activations

{{
  config(
    materialized = 'view',
    schema = 'deel_legal_entity',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as entity_management_product_activations_id,
        -- IDs
        status_changed_by_user_id,
        organization_id,
        legal_entity_id,

        -- Strings
        status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        first_activation_at::timestamp_tz as first_activation_at,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_legal_entity_stream', 'entity_management_product_activations') }}
    where "_meta/op" != 'd'
)

select *
from final
