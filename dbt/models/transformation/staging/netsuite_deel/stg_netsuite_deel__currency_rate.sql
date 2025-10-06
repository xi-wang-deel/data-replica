-- stg_netsuite_deel__currency_rate

{{
  config(
    materialized = 'view',
    schema = 'netsuite',
    unique_key = 'currency_rate_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as currency_rate_id,
        externalid as external_id,
        transactioncurrency as transaction_currency_id,
        basecurrency as base_currency_id,

        -- Strings
        fxsourcemethod as fx_source_method,

        -- Numerics
        exchangerate as exchange_rate,

        -- Booleans

        -- Dates
        effectivedate as effective_date,
        -- Timestamps
        lastmodifedby as last_modifed_by,
        lastmodifieddate as last_modified_date,
        date_deleted,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('netsuite2', 'currencyRate') }}
    where _fivetran_deleted = false
)

select *
from final
