{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"]
) }}

select
       bd.month,
       case
           when bd.bod_category in ('shield', 'premium') then 'saas_contractor'
           when bd.bod_category = 'other' then 'saas_eor'
           else bd.bod_category
        end as bod_category_group,
       {{ dbt_utils.surrogate_key(['month', 'bod_category_group']) }} as pkey,
       sum(bd.revenue) as revenue
from {{ ref('bod_q321_revenue') }} bd
group by 1,2,3