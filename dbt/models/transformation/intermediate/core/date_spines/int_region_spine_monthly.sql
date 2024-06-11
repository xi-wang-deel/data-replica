-- int_region_spine_monthly

{{
  config(
    materialized = 'table',
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core']
  )
}}

with organization_spine_monthly as (
    select
        date,
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code
    from {{ ref('int_organization_spine_monthly') }}
    group by all
),

gtm_spine_monthly as (
    select
        date,
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code
    from {{ ref('int_region_gtm_monthly') }}
    group by all
),

final as (
    select *
    from organization_spine_monthly

    union

    select *
    from gtm_spine_monthly
)

select
    {{ dbt_utils.generate_surrogate_key(['date', 'region', 'sub_region', 'segment', 'business_unit',
        'primary_product_code']) }} as unique_key,
    *
from final
