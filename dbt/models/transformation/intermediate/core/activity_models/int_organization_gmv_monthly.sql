-- int_organization_gmv_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with organization_gmv_daily as (
    select *
    from {{ ref('int_organization_gmv_daily') }}
),

organization_gmv_daily_agg as (
    select
        date_trunc(month, reporting_date::date) as reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        sum(gmv_amount_usd) as gmv_amount_usd,
        sum(gmv_paid_amount_usd) as gmv_paid_amount_usd,
        sum(gmv_processing_amount_usd) as gmv_processing_amount_usd,
        sum(gmv_pending_amount_usd) as gmv_pending_amount_usd,
        sum(gmv_open_amount_usd) as gmv_open_amount_usd
    from organization_gmv_daily
    group by 1, 2, 3, 4
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        gmv_amount_usd,
        gmv_paid_amount_usd,
        gmv_processing_amount_usd,
        gmv_pending_amount_usd,
        gmv_open_amount_usd
    from organization_gmv_daily_agg
)

select *
from final
