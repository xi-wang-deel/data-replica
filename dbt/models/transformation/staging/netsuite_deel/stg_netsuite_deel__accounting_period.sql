-- stg_netsuite_deel__accounting_period

{{
  config(
    materialized = 'view',
    schema = 'netsuite',
    unique_key = 'accounting_period_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as posting_period_id,

        -- Strings
        periodname as posting_period_name,
        -- Numerics

        -- Booleans

        -- Dates
        enddate as posting_date,

        -- Timestamps
        _fivetran_synced


        -- Semi-structured data

    from {{ source('netsuite2', 'accountingperiod') }}
    where _fivetran_deleted = false
)

select *
from final
