-- stg_deel_public__product_subscriptions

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

        -- IDs
        product_id,
        contract_signer_user_id as contract_signer_profile_id,
        organization_id,
        id as product_subscription_id,

        -- Strings
        status,

        -- Numerics
        min_seats_committed,
        min_period_committed,
        org_size_at_signing,

        -- Booleans

        -- Dates

        -- Timestamps
        start_date,
        cancelled_at,
        updated_at,
        expiration_date,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'product_subscriptions') }}
    where _fivetran_deleted = false
)

select *
from final
