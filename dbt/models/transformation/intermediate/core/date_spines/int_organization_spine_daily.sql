-- int_organization_spine_daily

{{
  config(
    materialized = 'table',
    transient = true,
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core', 'weekly_full_refresh']
  )
}}

select
    {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id']) }} as unique_key,
    reporting_date,
    organization_id
from {{ ref('int_organization_product_spine_daily') }}
group by 1, 2, 3
