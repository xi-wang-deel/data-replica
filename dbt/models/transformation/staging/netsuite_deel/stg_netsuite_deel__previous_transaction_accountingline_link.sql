-- stg_netsuite_deel__previous_transaction_accountingline_link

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
        {{ dbt_utils.generate_surrogate_key(['previousaccountingline', 'previousline', 'nextline', 'nextdoc', 'previousdoc']) }} as unique_key,

        -- IDs
        previousaccountingline::varchar as previous_accounting_line_id,
        previousline::varchar as previous_line_id,
        nextline::varchar as next_line_id,

        -- Strings
        accountingbook::varchar as accounting_book,
        previoustype::varchar as previous_type,
        nexttype::varchar as next_type,
        nextaccountingline::varchar as next_accounting_line,
        linktype::varchar as link_type,
        nextdoc::varchar as next_doc,
        previousdoc::varchar as previous_doc,

        -- Numerics
        amount,

        -- Booleans

        -- Dates

        -- Timestamps
        lastmodifieddate as last_modified_at,
        date_deleted as deleted_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('netsuite2', 'previoustransactionaccountinglinelink') }}
    where _fivetran_deleted = false
)

select *
from final
