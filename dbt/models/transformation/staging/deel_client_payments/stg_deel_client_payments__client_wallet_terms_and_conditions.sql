-- stg_deel_client_payments__client_wallet_terms_and_conditions

{{
  config(
    materialized = 'view',
    schema = 'deel_client_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as client_wallet_account_id,
        legal_entity_id,

        -- Strings
        terms_and_condition_accepted_by,
        -- Numerics


        -- Booleans

        -- Dates

        -- Timestamps
        terms_and_condition_accepted_at,
        created_at::timestamp_tz as created_at,
        updated_at


        -- Semi-structured data
    from {{ source('deel_client_payments_stream', 'client_wallet_terms_and_conditions') }}
    where "_meta/op" != 'd'
)

select *
from final
