-- stg_seeds__core_countries_deel_it

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        code as country_code,
        name as country_name,
        region as country_region,
        is_core as is_hofy_core_country
    from {{ ref('core_countries') }}

)

select * from final
