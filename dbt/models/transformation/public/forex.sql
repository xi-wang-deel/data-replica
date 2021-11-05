{{ config(
    materialized = 'view',
    tags = ['fx', 'adhoc'],
) }}

select
    conversion_date,
    from_currency,
    to_currency,
    rate,
    inserted_at
from 
    {{ source('api', 'forex_rates') }}


