-- stg_netsuite_deel__accounts.sql

{{
  config(
    materialized = 'view',
    schema = 'netsuite',
    unique_key = 'account_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as account_id,
        acctnumber as account_number,
        parent as parent_account_id,
        custrecordsubsidiary_id as account_subsidiary_id,
        custrecord_deel_rep_subsidiary as account_rep_subsidiary_id,
        -- Strings
        description as account_description,
        fullname as account_name,
        accttype as account_type,
        accountsearchdisplayname as display_name,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        _fivetran_synced
        -- Semi-structured data

    from {{ source('netsuite2', 'account') }}
    where _fivetran_deleted = false
)

select *
from final
