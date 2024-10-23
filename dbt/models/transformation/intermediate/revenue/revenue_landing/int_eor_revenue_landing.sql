--int_eor_revenue_landing.sql
{{ config(
    materialized = 'view',
    schema = 'revenue',
    tags = ['daily']
)
}}

with revenue as ( -- Gets only revenues
    select
        date_trunc('month', r.revenue_date) as revenue_month,
        r.contract_id,
        sum(r.revenue_in_usd) as revenue_in_usd
    from {{ ref('fact_revenues_base') }} as r
    where
        r.new_revenue_stream in ('EOR Monthly Fee')
        --we just use date from last 3 months on revenue landing
    group by all
),

revenue_landing as (
    select
        coalesce(a.reporting_month, o.reporting_month) as landing_forecast_month,
        coalesce(a.contract_id, o.contract_id) as contract_id,
        'EOR Monthly Fee' as new_revenue_stream,
        case
            when
                -- an EOR's last month management fee is sometimes charged as a one-time fee: this check prevents double-counting
                abs(coalesce(a.estimate_management_fee_revenue, 0) - coalesce(o.one_off_management_fee_revenue, 0)) <= 1
                then coalesce(a.estimate_management_fee_revenue, 0)
            else
                coalesce(a.estimate_management_fee_revenue, 0) + coalesce(o.one_off_management_fee_revenue, 0)
        end as landing_forecast_amount_usd

    from {{ ref('eor_recurrent_revenue_windows') }} as a
        full join {{ ref('eor_one_off_revenue') }} as o
            on
                a.contract_id = o.contract_id
                and a.reporting_month = o.reporting_month
    where a.estimate_management_fee_revenue is not null

    union all

    select
        reporting_month as landing_forecast_month,
        contract_id,
        'EOR Monthly Fee' as new_revenue_stream,
        sum(forecast_revenue) as landing_forecast_amount_usd --this case specifically we are summing because of the estimatives with contracts not created yet

    from {{ ref('eor_funnel_additions') }}
    group by all
),

final as (
    select
        rl.landing_forecast_month,
        rl.contract_id,
        rl.new_revenue_stream,
        rl.landing_forecast_amount_usd,
        r.revenue_in_usd as realized_revenue_usd

    from revenue_landing as rl
        left join revenue as r
            on
                rl.contract_id = r.contract_id
                and rl.landing_forecast_month = r.revenue_month
)


select
    *,
    {{ dbt_utils.generate_surrogate_key(['landing_forecast_month', 'contract_id', 'new_revenue_stream']) }} as unique_key
from final
