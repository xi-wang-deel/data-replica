--int_ic_revenue_landing.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['daily']
)
}}

with latest_revenues as ( -- Gets the latest monthly revenue for each contract
    select
        revenue_month,
        contract_id,
        new_revenue_stream,
        revenue_in_usd as revenue_m0,
        avg(nullif(revenue_in_usd, 0))
            over (partition by contract_id, new_revenue_stream order by revenue_month asc rows between 3 preceding and 1 preceding)
            as avg_revenue,
        coalesce(
            nullif(lag(nullif(revenue_in_usd, 0), 1) ignore nulls over (partition by contract_id, new_revenue_stream order by revenue_month), 0),
            revenue_in_usd
        ) as lastest_revenue
    from {{ ref('ic_revenue_windows') }}
),

base_month as ( -- Assigns each contract of each month into the defined cohorts to perdict the subsequent month
    select
        r.revenue_month,
        dateadd('month', 1, r.revenue_month) as following_revenue_month,
        r.contract_id,
        r.new_revenue_stream,
        l.avg_revenue,
        case
            when r.has_m0_revenue and r.has_m1_revenue and r.has_m2_revenue then 'Y3Y2Y1'
            when r.has_m0_revenue and r.has_m1_revenue and not r.has_m2_revenue then 'N3Y2Y1'
            when r.has_m0_revenue and not r.has_m1_revenue then 'N2Y1'
            when not r.has_m0_revenue and r.has_m1_revenue then 'Y2N1'
            when not r.has_m0_revenue and not r.has_m1_revenue and r.has_m2_revenue then 'Y3N2N1'
            when not r.has_m0_revenue and not r.has_m1_revenue and not r.has_m2_revenue then 'N3N2N1'
        end as cohort,
        sum(r.revenue_in_usd) as revenue_in_usd,
        coalesce(sum(l.lastest_revenue), 0) as latest_revenue_in_usd
    from {{ ref('ic_revenue_windows') }} as r
        left join latest_revenues as l
            on
                r.contract_id = l.contract_id
                and r.revenue_month = l.revenue_month
                and r.new_revenue_stream = l.new_revenue_stream
    group by all
),

forecast as ( -- Perform a contract level forecast for the next month
    select
        m.*,
        r.perc_new_contracts,
        case m.cohort
            when 'Y3Y2Y1' then r.y3y2y1
            when 'N3Y2Y1' then r.n3y2y1
            when 'N2Y1' then r.n2y1
            when 'Y2N1' then r.y2n1
            when 'Y3N2N1' then r.y3n2n1
            when 'N3N2N1' then r.n3n2n1
        end as cohort_rate,
        case
            when m.new_revenue_stream = 'Deel Shield Monthly Fee' then coalesce(m.avg_revenue, m.latest_revenue_in_usd)
            when m.new_revenue_stream = 'Contractor Monthly Fee' then m.latest_revenue_in_usd
        end as revenue_base,
        m.latest_revenue_in_usd * cohort_rate as next_month_forecasted_revenue
    from base_month as m
        left join {{ ref('ic_historic_rates_cohorts') }} as r
            on
                m.following_revenue_month = r.revenue_month
                and m.new_revenue_stream = r.new_revenue_stream
),

aggregated_forecast as ( -- Aggregates the contract-level forecast into monthly forecast
    select
        dateadd('month', 1, revenue_month) as landing_forecast_month,
        contract_id,
        new_revenue_stream,
        div0null(sum(next_month_forecasted_revenue), (1 - max(perc_new_contracts))) as forecasted_revenue
    from forecast
    group by all
),

total_realized_revenue as ( -- Gets the total monthly realized revenue
    select
        revenue_month,
        contract_id,
        new_revenue_stream,
        sum(revenue_in_usd) as realized_revenue_usd
    from {{ ref('ic_revenue_windows') }}
    group by all
),

adjusted_forecast as (
    select
        f.landing_forecast_month,
        f.contract_id,
        f.new_revenue_stream,
        case
        --landing forecast for current months or future have a better accuracy using the pure forecasted_revenue
            when
                f.new_revenue_stream = 'Deel Shield Monthly Fee' then f.forecasted_revenue
            when
                f.landing_forecast_month >= date_trunc('month', current_date)
                and f.new_revenue_stream = 'Contractor Monthly Fee'
                then f.forecasted_revenue
            --for past periods, we can use the realized revenue to tune up the accuracy
            else (1 - coalesce(c.perc_revenue_realized, 1)) * f.forecasted_revenue + r.realized_revenue_usd
        end as landing_forecast_amount_usd, -- Realized revenue + (1 - Recog. rate) * forecasted revenue
        r.realized_revenue_usd -- Recognized revenue to date
    from aggregated_forecast as f
        left join {{ ref('ic_recognition_curve') }} as c
            on
                c.days = datediff('day', f.landing_forecast_month, current_date) - 1
                and f.new_revenue_stream = c.new_revenue_stream
        left join total_realized_revenue as r
            on
                f.landing_forecast_month = r.revenue_month
                and f.new_revenue_stream = r.new_revenue_stream
                and f.contract_id = r.contract_id
    where
        f.forecasted_revenue is not null
        and f.landing_forecast_month between dateadd('month', -3, current_date()) and current_date()
),

adjusted_forecast_without_deactivated as (
    select
        a.*,
        case
            when
                a.realized_revenue_usd is null
                and c.deactivated_at is not null
                and c.deactivated_at < date_trunc('month', add_months(a.landing_forecast_month, -1))
                then 1
            else 0
        end as deactivated
    from adjusted_forecast as a
        left join {{ ref('int_contracts') }} as c
            on a.contract_id = c.contract_id
),

final as (
    select
        landing_forecast_month,
        contract_id,
        new_revenue_stream,
        landing_forecast_amount_usd,
        realized_revenue_usd
    from adjusted_forecast_without_deactivated
    where deactivated = 0
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['landing_forecast_month', 'contract_id', 'new_revenue_stream']) }} as unique_key
from final
