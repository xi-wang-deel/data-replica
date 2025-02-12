-- int_region_spine_monthly

{{
  config(
    materialized = 'table',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as reporting_month
    from {{ ref('int_date') }}
    where date <= current_date() + interval '12 months'
),

regions as (
    select distinct
        deel_region as region,
        sub_region
    from {{ ref('stg_seeds_countries') }}

    union

    select distinct
        deel_region as region,
        'no_sub_region_attributed' as sub_region
    from {{ ref('stg_seeds_countries') }}

    union

    select
        'no_region_attributed' as region,
        'no_sub_region_attributed' as sub_region
    from {{ ref('stg_seeds_countries') }}
),

segments as (
    select 'SMB' as segment
    union
    select 'MM' as segment
    union
    select 'ENT' as segment
    union
    select 'no_segment_attributed'
),

business_units as (
    select distinct
        business_unit,
        primary_product_code as primary_product_code
    from {{ ref('stg_seeds_business_units') }}

    union

    select distinct
        business_unit,
        'no_primary_product_attributed' as primary_product_code
    from {{ ref('stg_seeds_business_units') }}

    union

    select
        'no_business_unit_attributed' as business_unit,
        'no_primary_product_attributed' as primary_product_code
),

distinct_combinations as (
    select distinct
        regions.region,
        regions.sub_region,
        segments.segment,
        business_units.business_unit,
        business_units.primary_product_code
    from
        regions,
        segments,
        business_units
),

final as (
    select
        oas.reporting_month,
        dc.region,
        dc.sub_region,
        dc.segment,
        dc.business_unit,
        dc.primary_product_code
    from date_base as oas
        cross join distinct_combinations as dc
)

select
    {{ dbt_utils.generate_surrogate_key(['reporting_month', 'region', 'sub_region', 'segment', 'business_unit',
        'primary_product_code']) }} as unique_key,
    *
from final
