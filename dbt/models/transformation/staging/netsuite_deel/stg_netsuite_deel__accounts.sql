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

        -- Strings
        description as account_description,
        fullname as account_name,
        accttype as account_type,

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
