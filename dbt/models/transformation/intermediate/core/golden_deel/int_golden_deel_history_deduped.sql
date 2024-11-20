-- int_golden_deel_history_deduped.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'product', 'golden_deel'],
) }}

select
    {{ dbt_utils.generate_surrogate_key(['organization_id', 'observed_at::date']) }} as unique_key,
    observed_at::date as observed_date,
    * exclude (golden_deel_history_id, observed_at)
from {{ ref('int_golden_deel_history') }}
qualify row_number() over (partition by organization_id, observed_at::date order by observed_at desc) = 1
