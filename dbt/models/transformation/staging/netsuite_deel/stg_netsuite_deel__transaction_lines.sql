-- stg_netsuite_deel__transaction_lines.sql

{{
  config(
    materialized = 'table',
    schema = 'netsuite',
    unique_key = 'uniquekey',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        uniquekey as unique_key,
        transaction as transaction_id,
        expenseaccount as account_id,

        -- Strings
        memo,
        -- Numerics
        netamount as net_amount,

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

    from {{ source('netsuite2', 'transactionline') }}
    where _fivetran_deleted = false
)

select *
from final
