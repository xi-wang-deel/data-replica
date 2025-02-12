-- int_country.sql
-- This model has been deprecated, instead you should use the stg_seeds_countries model

{{ config(
    materialized = 'view',
    tags = ['daily'],
    schema = 'utils',
    enabled = false,
) }}

with final as (
    select
        *
    from {{ ref('stg_seeds_countries') }}
)

select *
from final
