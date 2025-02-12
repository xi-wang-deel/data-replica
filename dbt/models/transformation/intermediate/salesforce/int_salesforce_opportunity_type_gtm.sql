-- int_salesforce_opportunity_type_gtm.sql

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['salesforce']
) }}

with line_items as (
    select * from {{ ref('stg_salesforce_deel__opportunity_line_items') }}
),

opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

primary_products_mapping as (
    select * from {{ ref('stg_seeds_business_units_product_code_mapping') }}
),

line_items_primary_products as (
    select
        li.*,
        pcm.primary_product_code
    from line_items as li
        left join primary_products_mapping as pcm
            on li.product_code = pcm.domain_product_name
),

revenue as (
    select * from {{ ref('fact_revenues_base') }}
),

revenue_streams as (
    select * from {{ ref('stg_deel_revenue__revenue_streams') }}
),

revenue_by_product_daily as ( -- Extract dates where each account + product had revenue
    select
        r.account_id,
        r.primary_product_code,
        r.revenue_date
    from revenue as r
        inner join revenue_streams as rs
            on r.revenue_stream_id = rs.revenue_stream_id
    where rs.is_saas
    group by 1, 2, 3
),

max_revenue_dates as ( -- Identify the last date before each opp when each account had revenue on the same product + overall
    select
        li.line_item_id,
        li.opportunity_id,
        o.opportunity_created_at::date as opportunity_created_date,
        li.primary_product_code,
        max(rpd.revenue_date) as max_product_revenue_date,
        max(rd.revenue_date) as max_account_revenue_date

    from line_items_primary_products as li
        inner join opportunities as o
            on li.opportunity_id = o.opportunity_id
        left join revenue_by_product_daily as rpd
            on
                o.account_id = rpd.account_id
                and li.primary_product_code = rpd.primary_product_code
                and rpd.revenue_date < o.opportunity_created_at::date
        left join revenue_by_product_daily as rd
            on
                o.account_id = rd.account_id
                and rd.revenue_date < o.opportunity_created_at::date
    group by 1, 2, 3, 4
),

with_types as ( -- Set gtm_revenue_type based on the last revenue date for each product + for the account overall
    select
        line_item_id,
        opportunity_id,
        datediff(
            'days', max_product_revenue_date,
            opportunity_created_date
        ) as last_product_revenue_date_diff,
        datediff(
            'days', max_account_revenue_date,
            opportunity_created_date
        ) as last_account_revenue_date_diff,
        case
            when primary_product_code is null then 'no_products'
            when last_account_revenue_date_diff is null then 'new_logo'
            when last_account_revenue_date_diff > 180 then 'returning_logo'
            when
                last_account_revenue_date_diff <= 180
                and (
                    last_product_revenue_date_diff > 180
                    or last_product_revenue_date_diff is null
                ) then 'cross_sell'
            else 'expansion'
        end as opportunity_type_gtm
    from max_revenue_dates
),

final as (
    select
        line_item_id,
        opportunity_id,
        opportunity_type_gtm
    from with_types
)

select * from final
