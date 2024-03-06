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
        zendesk_employee_country,
        is_european_union,
        region_tier
    from {{ ref('countries') }}
)

select *
from final
