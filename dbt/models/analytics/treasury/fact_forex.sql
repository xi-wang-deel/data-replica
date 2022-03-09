{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "transform"]
) }}

select
    fx.conversion_date,
    fx.from_currency,
    fx.to_currency,
    avg(fx.rate) as fx_rate

from
     {{ ref('forex') }} as fx
group by 1,2,3