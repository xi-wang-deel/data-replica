-- dim_treasury_transfers

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    unique_key = 'transfers_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        transfers_id,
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
        updated_at

        -- Semi-structured data
    from
        {{ ref('stg_deel_treasury__transfers') }}
)

select * from final
