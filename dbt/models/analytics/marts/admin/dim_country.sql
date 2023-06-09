-- dim_country.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['seed']
) }}

with final as (
    select
        alpha_2,
        alpha_3,
        name,
        webflow_name,
        numeric as country_id,
        official_name,
        common_name,
        deel_mobility_region,
        deel_region,
        sub_region,
        deel_supported,
        currency,
        currency_code,
        currency_number as currency_id,
        rating,
        region_tier,
        zendesk_employee_country
    from {{ ref('countries') }}
    order by 1
)

select *
from final
