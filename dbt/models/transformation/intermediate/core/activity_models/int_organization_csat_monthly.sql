-- int_organization_csat_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with organization_csat_daily as (
    select *
    from {{ ref('int_organization_csat_daily') }}
),

organization_csat_daily_agg as (
    select
        date_trunc(month, reporting_date::date) as reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        sum(csat_reviews_submitted) as csat_reviews_submitted,
        sum(csat_reviews_submitted_good) as csat_reviews_submitted_good,
        sum(csat_reviews_submitted_bad) as csat_reviews_submitted_bad,
        sum(csat_reviews_submitted_neutral) as csat_reviews_submitted_neutral
    from organization_csat_daily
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
        csat_reviews_submitted,
        csat_reviews_submitted_good,
        csat_reviews_submitted_bad,
        csat_reviews_submitted_neutral
    from organization_csat_daily_agg
)

select *
from final
