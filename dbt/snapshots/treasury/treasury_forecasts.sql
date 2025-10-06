-- treasury_forecasts.sql

{% snapshot treasury_forecasts_snapshot %}

{{ config(
    tags = ['daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'forecast_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}



-- this snapshot is disabled

select 
    id as forecast_id,
    financialaccountid as financial_account_id,
    forecastcategoryid as forecast_category_id,
    forecasttype as forecast_type,
    amount,
    forecastdate as forecast_date,
    metadata,

    createdat as created_at,
    null as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'forecasts') }}

{% endsnapshot %}
