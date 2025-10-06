-- stg_netsuite_deel__transaction_lines.sql

{{
  config(
    materialized = 'view',
    schema = 'netsuite',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        uniquekey as unique_key,
        id as transaction_line_id,
        transaction as transaction_id,
        expenseaccount as account_id,
        custcol_original_deposit_invoiceid,
        custcol_deal_inv_number,
        entity as entity_id,
        subsidiary as subsidiary_id,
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
