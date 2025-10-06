-- stg_netsuite_deel__transaction_accountingline

{{
  config(
    materialized = 'view',
    schema = 'netsuite_deel',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['transaction', 'transactionline', 'accountingbook']) }} as unique_key,

        -- IDs
        transaction::varchar as transaction_id,
        transactionline::varchar as transaction_line_id,

        -- Strings
        account::varchar as account,
        accountingbook::varchar as accounting_book,
        accounttype::varchar as account_type,

        -- Numerics
        credit,
        amount,
        paymentamountunused as payment_amount_unused,
        paymentamountused as payment_amount_used,
        exchangerate as exchange_rate,
        netamount as net_amount,
        amountlinked as amount_linked,
        debit,
        amountpaid as amount_paid,
        amountunpaid as amount_unpaid,

        -- Booleans

        -- Dates

        -- Timestamps
        lastmodifieddate as last_modified_at,
        date_deleted as deleted_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('netsuite2', 'transactionaccountingline') }}
    where _fivetran_deleted = false
)

select *
from final
