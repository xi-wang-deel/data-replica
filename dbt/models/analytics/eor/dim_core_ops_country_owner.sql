{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    c.name as country,
    c.alpha_2 as country_code,
    e.core_ops_country_owner_name,
    e.core_ops_country_owner_email
from {{ ref('dim_eors') }} e
left join {{ ref('dim_country') }} c on c.alpha_2 = e.country
where e.core_ops_country_owner_name is not null
group by 1, 2, 3, 4