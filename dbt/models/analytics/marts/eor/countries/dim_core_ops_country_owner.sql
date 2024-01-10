{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    c.name as country,
    c.alpha_2 as country_code,
    e.country_owner_email as core_ops_country_owner_email,
    e.country_owner_email as core_ops_country_owner_name
from
    {{ ref('dim_eor_country_data') }} as e
    left join {{ ref('dim_country') }} as c on e.country_code = c.alpha_2
where e.country_owner_email is not null
group by 1, 2, 3, 4
