-- stg_deel_treasury__funding_account_mappings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as funding_account_mappings_id,
        receiver_financial_account_id,
        sender_financial_account_id,
        sender_currency_id,
        creator_id,

        -- Strings
        payment_type,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data
    from
        {{ source('deel_treasury', 'funding_account_mappings') }}
    where not _fivetran_deleted
)

select * from final
