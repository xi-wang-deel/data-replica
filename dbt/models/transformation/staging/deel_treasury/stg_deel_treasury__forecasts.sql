-- stg_deel_treasury__forecasts.sql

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
        id as forecast_id,
        financialaccountid as financial_account_id,
        forecastcategoryid as forecast_category_id,
        -- Strings
        forecasttype as forecast_type,
        -- Numerics
        amount,
        -- Booleans
        -- Dates
        -- Timestamps
        forecastdate as forecast_date,
        createdat as created_at,
        _fivetran_synced
        -- Semi-structured data
    from
        {{ source('deel_treasury', 'forecasts') }}
    where not _fivetran_deleted
)

select * from final
