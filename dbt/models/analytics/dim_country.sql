{{config(
    materialized = "table",
    database = "analytics"
)}}

select country_code, country_name, country_code_3, region, sub_region
from {{ ref('dim_country_') }}
order by 1