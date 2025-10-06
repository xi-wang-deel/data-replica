-- revenue_summary.sql

{{ config(
    materialized = "table", 
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"]
) }}

with rev_development as (
    select
        rs.revenue_stream,
        sum(case when date_part('day', fr.revenue_date) <= date_part('day', current_timestamp) - 1 then fr.revenue_in_usd else 0 end)
            as revenue_mtd_last_3_months,
        sum(fr.revenue_in_usd) as revenue_total_last_3_months
    from
        {{ ref('fact_revenues') }} as fr
        inner join {{ ref('dim_revenue_stream') }} as rs
            on fr.revenue_stream_id = rs.revenue_stream_id
    where
        to_char(fr.revenue_date, 'YYYY-MM') in (
            to_char(current_timestamp - interval '1 month', 'YYYY-MM'),
            to_char(current_timestamp - interval '2 month', 'YYYY-MM'),
            to_char(current_timestamp - interval '3 month', 'YYYY-MM')
        )
    group by 1
    order by 1
),

rev_stats as (
    select
        date_trunc('month', fr.revenue_date) as reporting_month,
        rs.revenue_stream,
        rs.revenue_category,
        sum(fr.revenue_in_usd) as actual_revenue,
        sum(case when date_part('day', fr.revenue_date) <= date_part('day', current_timestamp) - 1 then fr.revenue_in_usd else 0 end)
            as actual_revenue_mtd
    from
        {{ ref('fact_revenues') }} as fr
        inner join {{ ref('dim_revenue_stream') }} as rs
            on fr.revenue_stream_id = rs.revenue_stream_id
    where
        date_trunc('month', fr.revenue_date) >= '2021-01-01'
    group by 1, 2, 3
    order by 1
),

eor_contracts_input as (
    select
        sum(case when month < date_trunc('month', current_timestamp) then monthly_count else 0 end)
            as count_eor_contracts_active_in_last_3_mths,
        sum(case when month >= date_trunc('month', current_timestamp) then monthly_count else 0 end)
            as count_eor_contracts_active_this_month
    from (
        select
            date_trunc('month', date) as month,
            count(distinct contract_id) as monthly_count
        from
            {{ ref('int_contract_activity_daily') }}
        where
            date > date_trunc('month', current_timestamp - interval '3 months')
            and contract_type_main = 'eor'
            and is_active_on_date
            and is_month_last_day_or_now = 1
        group by 1
    )
),

eor_revenue_input as (
    select sum(fr.revenue_in_usd) as eor_revenue_in_usd_last_3_months
    from
        {{ ref('fact_revenues') }} as fr
        inner join {{ ref('dim_revenue_stream') }} as dr
            on fr.revenue_stream_id = dr.revenue_stream_id
    where
        dr.revenue_stream = 'eorRevenues'
        and fr.revenue_date >= date_trunc('month', current_timestamp - interval '3 months')
        and fr.revenue_date < date_trunc('month', current_timestamp)
),

final as (
    select
        coalesce(rf.revenue_stream, rs.revenue_stream) as revenue_stream,
        coalesce(rf.reporting_month, rs.reporting_month) as reporting_month,
        case
            when rf.reporting_month = (date_trunc('month', current_timestamp)) then 1
            else 0
        end as is_current_month,
        drs.business_unit,
        drs.revenue_stream_id,
        drs.new_revenue_stream,
        drs.is_recurring,
        drs.is_saas,
        sum(rf.bod_target) as bod_target_revenue,
        sum(rf.internal_target) as internal_target_revenue,
        sum(rs.actual_revenue) as actual_revenue,
        sum(case
            when rf.reporting_month = (date_trunc('month', current_timestamp)) and rf.revenue_stream in ('eorRevenues')
                then
                    greatest(
                        round(
                            eci.count_eor_contracts_active_this_month
                            * (eri.eor_revenue_in_usd_last_3_months / nullif(eci.count_eor_contracts_active_in_last_3_mths, 0))
                        ),
                        rs.actual_revenue
                    )
            when rf.reporting_month = (date_trunc('month', current_timestamp))
                then round(rs.actual_revenue_mtd / nullif((rh.revenue_mtd_last_3_months / nullif(rh.revenue_total_last_3_months, 0)), 0))
            else 0
        end) as eom_projected_revenue
    from
        {{ ref('stg_google_sheets_deel__revenue_forecast_input') }} as rf
        full join rev_stats as rs
            on
                rf.revenue_stream = rs.revenue_stream
                and rf.reporting_month = rs.reporting_month
        left join {{ ref('dim_revenue_stream') }} as drs
            on coalesce(rf.revenue_stream, rs.revenue_stream) = drs.revenue_stream
        left join rev_development as rh
            on rf.revenue_stream = rh.revenue_stream
        left join eor_contracts_input as eci
            on 1 = 1
        left join eor_revenue_input as eri
            on 1 = 1
    group by all
    order by 1, 2
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['revenue_stream', 'reporting_month']) }} as unique_key
from final
