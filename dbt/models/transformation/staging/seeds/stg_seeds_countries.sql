-- stg_seeds_countries.sql

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['daily']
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
        deel_region,
        sub_region,
        deel_supported,
        currency,
        currency_code,
        currency_number as currency_id,
        rating,
        zendesk_employee_country,
        is_european_union,
        region_tier,
        payroll_region,
        payroll_subregion,
        payroll_region_tier
    from {{ ref('countries') }}
)

select *
from final
