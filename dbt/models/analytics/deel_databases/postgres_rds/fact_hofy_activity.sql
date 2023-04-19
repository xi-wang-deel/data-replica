{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hofy", "hourly"]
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

hofy_equipments as (

    select

        h.hofy_equipment_id,
        h.delivered_at,
        h.collection_requested_at,
        h.contract_id,
        h.created_at,
        h.monthly_invoicing_start_date

    from {{ active_snapshot('hofy_equipment_snapshot') }} as h

),

final as (

    select
        {{ dbt_utils.surrogate_key(['h.hofy_equipment_id', 'd.date']) }} as unique_key,

        d.date,
        d.is_month_last_day_or_now,

        h.hofy_equipment_id,
        h.delivered_at,
        h.collection_requested_at,
        h.contract_id,
        h.created_at,
        h.monthly_invoicing_start_date

from date_base as d
    left join hofy_equipments as h
        on d.date between h.delivered_at and coalesce(h.collection_requested_at, current_date())
)

select *
from final
