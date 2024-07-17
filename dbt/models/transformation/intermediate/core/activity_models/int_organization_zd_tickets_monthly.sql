-- int_organization_zd_tickets_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with organization_zd_tickets_daily as (
    select *
    from {{ ref('int_organization_zd_tickets_daily') }}
),

organization_zd_tickets_agg as (
    select
        date_trunc(month, reporting_date::date) as reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        sum(zd_tickets_created) as zd_tickets_created,
        sum(zd_tickets_first_escalated) as zd_tickets_first_escalated,
        sum(zd_tickets_solved) as zd_tickets_solved
    from organization_zd_tickets_daily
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
        zd_tickets_created,
        zd_tickets_first_escalated,
        zd_tickets_solved
    from organization_zd_tickets_agg
)

select *
from final
