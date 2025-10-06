-- stg_deel_treasury__transfers.sql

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
        id as transfers_id,
        authorizer_id,
        currency_id,
        creator_id,
        funding_account_mapping_id,
        source_financial_account_id,
        destination_financial_account_id,
        incoming_financial_transaction_id,
        outgoing_financial_transaction_id,

        -- Strings
        status,
        client_ref,
        creator_type,

        -- Numerics
        amount,

        -- Booleans
        -- Dates
        -- Timestamps
        authorised_at,
        created_at,
        updated_at,

        -- Semi-structured data
        result

    from
        {{ source('deel_treasury', 'transfers') }}
    where not _fivetran_deleted
)

select * from final
