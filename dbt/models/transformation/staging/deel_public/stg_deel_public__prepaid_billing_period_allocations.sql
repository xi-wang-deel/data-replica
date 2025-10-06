-- stg_deel_public__prepaid_billing_period_allocations

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as prepaid_billing_period_allocation_id,

        -- IDs
        prepaid_billing_period_id,
        organization_id,
        legal_entity_id,

        -- Strings
        product_type,

        -- Numerics
        amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'prepaid_billing_period_allocations') }}
    where _fivetran_deleted = false
)

select *
from final
