{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"]
) }}

select
       bd.month,
       case
           when bd.bod_category in ('shield', 'premium') then 'SaaS Contractor'
           when bd.bod_category = 'other' then 'SaaS EOR'
           else bd.bod_category
        end as bod_category_group,
       {{ dbt_utils.generate_surrogate_key(['month', 'bod_category_group']) }} as pkey,
       round(sum(bd.revenue)) as revenue
from {{ ref('bod_q321_revenue') }} bd
group by 1,2,3

union all

select
    to_char(fr.revenue_date, 'YYYY-MM-01') as month,
    rs.bod_revenue_category,
    {{ dbt_utils.generate_surrogate_key(['month', 'rs.bod_revenue_category']) }} as pkey,
    round(sum(fr.revenue_in_usd)) as revenue
from {{ ref('fact_revenues') }} fr
join {{ ref('dim_revenue_stream') }} rs
    on rs.revenue_stream_id = fr.revenue_stream_id
where to_char(fr.revenue_date, 'YYYY-MM-01') not in (select distinct month from {{ ref('bod_q321_revenue') }})
group by 1,2
