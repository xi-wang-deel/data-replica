-- dim_country.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily'],
    schema = 'utils'
) }}

with final as (
    select
        alpha_2,
        alpha_3,
        name,
        webflow_name,
        country_id,
        official_name,
        common_name,
        deel_region,
        sub_region,
        deel_supported,
        currency,
        currency_code,
        currency_id,
        rating,
        zendesk_employee_country,
        is_european_union,
        region_tier,
        payroll_region,
        payroll_subregion,
        payroll_region_tier
    from {{ ref('stg_seeds_countries') }}
)

select *
from final
