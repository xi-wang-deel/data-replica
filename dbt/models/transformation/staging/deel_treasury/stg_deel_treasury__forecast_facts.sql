-- stg_deel_treasury__forecast_facts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['hourly'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as forecast_fact_id,
        financialaccountid as financial_account_id,
        forecastcategoryid as forecast_category_id,
        -- Strings
        forecasttype as forecast_type,
        -- Numerics
        amount,
        -- Booleans
        -- Dates
        -- Timestamps
        createdat as created_at,
        forecastdate as forecast_date,
        _fivetran_synced
        -- Semi-structured data
    from {{ source('deel_treasury', 'forecast_facts') }}
    where not _fivetran_deleted
)

select *
from final
