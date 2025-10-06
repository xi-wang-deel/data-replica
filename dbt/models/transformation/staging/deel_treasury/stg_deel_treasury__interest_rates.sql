-- stg_deel_treasury__interest_rates

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as interest_rate_id,
        provider,

        -- Strings
        currency,

        -- Numerics
        credit_base_rate,
        debit_base_rate,

        -- Booleans

        -- Dates

        -- Timestamps
        date,
        created_at,
        _fivetran_synced,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_treasury', 'interest_rates') }}
    where _fivetran_deleted = false
)

select *
from final
