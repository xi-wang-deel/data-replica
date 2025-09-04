-- int_deel_it_industry_top_20_by_tcv

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with bookings as (

    select
        reporting_date,
        organization_id,
        tcv_gbp
    from {{ ref('int_deel_it_bookings') }}

),

industries as (

    select
        organization_id,
        industry_l1
    from {{ ref('int_deel_it_accounts') }}
    where
        is_customer
        and not is_deleted
        and industry_l1 is not null
        and industry_l1 not in ('Not Mapped', '-')

),

tcv_by_industry as (

    select
        industries.industry_l1,
        sum(bookings.tcv_gbp) as sum_tcv_gbp
    from industries
        inner join bookings
            on industries.organization_id = bookings.organization_id
    group by industries.industry_l1
    order by sum_tcv_gbp desc
    limit 20

)

select industry_l1 from tcv_by_industry
