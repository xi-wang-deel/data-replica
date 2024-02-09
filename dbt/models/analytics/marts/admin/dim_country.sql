-- dim_country.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['seed']
) }}

with final as (
    select
        c.alpha_2,
        c.alpha_3,
        c.name,
        c.webflow_name,
        c.numeric as country_id,
        c.official_name,
        c.common_name,
        c.deel_mobility_region,
        c.deel_region,
        c.sub_region,
        c.deel_supported,
        c.currency,
        c.currency_code,
        c.currency_number as currency_id,
        c.rating,
        c.region_tier,
        c.zendesk_employee_country,
        c.is_european_union,
        r.sales_region,
        r.sales_subregion,
        r.sales_tier,
        r.sales_team,
        m.mkt_region_tier
    from {{ ref('countries') }} as c
        left join {{ ref('stg_google_sheets_deel__revops_country_tier') }} as r
            on c.alpha_2 = r.alpha_2
        left join {{ ref('stg_google_sheets_deel__mkt_country_tier') }} as m
            on c.alpha_2 = m.alpha_2
    order by 1
)

select *
from final
