{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select
    date_trunc('day', fx.conversion_date) as conversion_date,
    fx.from_currency,
    fx.to_currency,
    round(avg(fx.rate),6) as fx_rate

from
     {{ ref('forex') }} as fx
group by 1,2,3