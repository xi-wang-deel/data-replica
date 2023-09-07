{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"]
) }}

with rev_development as (
    select
        rs.revenue_stream,
        sum(case when date_part('day', fr.revenue_date) <= date_part('day', current_timestamp) - 1 then fr.revenue_in_usd else 0 end) as revenue_mtd_last_3_months,
        sum(fr.revenue_in_usd) as revenue_total_last_3_months
    from
        {{ ref('fact_revenues') }} fr
        join {{ ref('dim_revenue_stream') }} rs
            on rs.revenue_stream_id = fr.revenue_stream_id
    where
        to_char(fr.revenue_date, 'YYYY-MM') in (to_char(current_timestamp - interval '1 month', 'YYYY-MM'), to_char(current_timestamp - interval '2 month', 'YYYY-MM'), to_char(current_timestamp - interval '3 month', 'YYYY-MM'))
    group by 1
    order by 1
),

rev_stats as (
    select
        to_char(fr.revenue_date, 'YYYY-MM') as month,
        rs.revenue_stream,
        rs.revenue_category,
        round(sum(fr.revenue_in_usd)) as actual_revenue,
        round(sum(case when date_part('day', fr.revenue_date) <= date_part('day', current_timestamp) - 1 then fr.revenue_in_usd else 0 end)) as actual_revenue_mtd
    from
        {{ ref('fact_revenues') }} fr
        join {{ ref('dim_revenue_stream') }} rs
            on rs.revenue_stream_id = fr.revenue_stream_id
    where
        to_char(fr.revenue_date, 'YYYY-MM') >= '2021-01'
    group by 1,2,3
    order by 1
),

daily_eor_count as (
    select
        date as day,
        is_month_last_day_or_now,
        count(distinct contract_id) as count_eor_contracts_active
    from
        {{ ref('all_contracts_activity') }}
    where
        contract_type_main = 'eor'
        and date >= date_trunc('month', current_timestamp - interval '3 months')
    group by 1,2
),

eor_contracts_input as (
    select
        sum(case when day < date_trunc('month', current_timestamp) then count_eor_contracts_active else 0 end) as count_eor_contracts_active_in_last_3_mths,
        sum(case when day > date_trunc('month', current_timestamp) then count_eor_contracts_active else 0 end) as count_eor_contracts_active_this_month
    from daily_eor_count
    where
        is_month_last_day_or_now = 1
        and day >= date_trunc('month', current_timestamp - interval '3 months')
),

eor_revenue_input as (
    select sum(fr.revenue_in_usd) as eor_revenue_in_usd_last_3_months
    from
        {{ ref('fact_revenues') }} fr
        join {{ ref('dim_revenue_stream') }} dr
            on dr.revenue_stream_id = fr.revenue_stream_id
    where
        dr.revenue_stream = 'eorRevenues'
        and fr.revenue_date >= date_trunc('month', current_timestamp - interval '3 months')
        and fr.revenue_date < date_trunc('month', current_timestamp)
)

select
    rf.revenue_stream,
    rf.month,
    case
        when rf.month = (to_char(current_timestamp, 'YYYY-MM')) then 1
        else 0
    end as is_current_month,
    rf.bod_target as bod_target_revenue,
    rf.internal_target as internal_target_revenue,
    rs.actual_revenue,
    case
        when rf.month = (to_char(current_timestamp, 'YYYY-MM')) and rf.revenue_stream in ('eorRevenues') then
            greatest(round(eci.count_eor_contracts_active_this_month * (eri.eor_revenue_in_usd_last_3_months / nullif(eci.count_eor_contracts_active_in_last_3_mths,0))),
                           rs.actual_revenue)
        when rf.month = (to_char(current_timestamp, 'YYYY-MM'))
            then round(rs.actual_revenue_mtd / nullif((rh.revenue_mtd_last_3_months / nullif(rh.revenue_total_last_3_months,0)),0))
        else 0
    end as eom_projected_revenue
from
    {{ source('google_sheets', 'revenue_forecast_input') }} rf
    left join rev_stats rs
        on rs.revenue_stream = rf.revenue_stream
            and rs.month = rf.month
    left join rev_development rh
        on rh.revenue_stream = rf.revenue_stream
    left join eor_contracts_input eci
        on 1 = 1
    left join eor_revenue_input eri
        on 1 = 1
order by 1,2
