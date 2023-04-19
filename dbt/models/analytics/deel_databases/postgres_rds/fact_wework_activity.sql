{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["wework", "hourly"]
) }}


with date_base as (

    select
        d.date,
        case
            when date = last_day(date) and date_trunc('month', date) != date_trunc('month', current_date()) then 1
            when date = current_date() then 1
            else 0
        end as is_month_last_day_or_now

    from {{ ref('dim_date') }} as d
    where date <= current_date()

),

wework_accesses as (

    select

        w.id,
        w.activated_at,
        w.cancelled_at,
        w.contract_id,
        w.created_at

    from {{ active_snapshot('wework_access_snapshot') }} as w

),

final as (

    select
        {{ dbt_utils.surrogate_key(['w.id', 'd.date']) }} as unique_key,

        d.date,
        d.is_month_last_day_or_now,

        w.id,
        w.activated_at,
        w.cancelled_at,
        w.contract_id,
        w.created_at

from date_base as d
    left join wework_accesses as w
        on d.date between w.activated_at and coalesce(w.cancelled_at, current_date())
)

select *
from final
